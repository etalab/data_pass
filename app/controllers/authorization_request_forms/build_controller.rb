class AuthorizationRequestForms::BuildController < AuthorizationRequestFormsController
  helper AuthorizationRequestsHelpers
  include AuthorizationRequestsHelpers

  include Wicked::Wizard::Translated

  rescue_from Wicked::Wizard::InvalidStepError do
    raise ActiveRecord::RecordNotFound
  end

  prepend_before_action :configure_steps

  def show
    authorize @authorization_request, :show?

    reveal_errors_of_step_to_complete if flash[:step_to_complete] == step.to_s

    render_wizard
  end

  def update
    if final_submit?
      submit
    else
      authorize @authorization_request, :update?

      organizer = organizer_for_update

      @authorization_request = organizer.authorization_request

      if organizer.success? && save_only?
        save_only
      elsif organizer.success?
        save_and_continue
      else
        error_message_for_authorization_request(@authorization_request, key: 'authorization_request_forms.build.update')

        render_wizard(@authorization_request, status: :unprocessable_content)
      end
    end
  end

  private

  def save_only
    success_message_for_authorization_request(@authorization_request, key: 'authorization_request_forms.update', tiny: true)

    redirect_to wizard_path
  end

  def save_and_continue
    step_to_complete = @authorization_request.first_incomplete_step_before(@authorization_request.current_build_step)

    if step_to_complete
      send_back_to(step_to_complete)
    else
      save_current_step

      redirect_to next_wizard_path
    end
  end

  def send_back_to(step_to_complete)
    translated_step = wizard_translate(step_to_complete)
    cookies[current_build_step_cache_key] = { value: translated_step, expires: 7.days.from_now }
    flash[:step_to_complete] = translated_step

    redirect_to wizard_path(translated_step)
  end

  def reveal_errors_of_step_to_complete
    @authorization_request.current_build_step = wizard_value(step)
    @authorization_request.validate

    error_message_for_authorization_request(@authorization_request, key: 'authorization_request_forms.build.update')
  end

  def authorization_request_params
    super.merge(current_build_step: wizard_value(params[:id]))
  end

  def update_save_context
    if save_only?
      :save_within_wizard
    else
      super
    end
  end

  def save_current_step
    cookies[current_build_step_cache_key] = { value: next_step, expires: 7.days.from_now }
  end

  def extract_authorization_request
    @authorization_request = AuthorizationRequest.find(params.expect(:authorization_request_id)).decorate
  end

  def configure_steps
    extract_authorization_request_form

    self.steps = @authorization_request_form.steps.pluck(:name)
  end

  def finish_wizard_path
    summary_authorization_request_form_path(form_uid: @authorization_request.form_uid, id: @authorization_request.id)
  end

  def save_only?
    params.key?(:save)
  end
end
