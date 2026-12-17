module AuthorizationRequestSubmissionResponses
  extend ActiveSupport::Concern

  include AuthorizationRequestsFlashes

  private

  def render_submit_failure
    if @authorization_request.definition.feature?(:submit_errors_in_own_summary)
      @summary_before_submit = true

      render helpers.summary_template(@authorization_request.definition), formats: :html, status: :unprocessable_content
    else
      error_message_for_authorization_request(@authorization_request, key: 'authorization_request_forms.submit', include_model_errors: true)

      respond_to do |format|
        format.turbo_stream { render 'authorization_request_forms/submit' }
        format.html { render 'authorization_request_forms/summary', status: :unprocessable_content }
      end
    end
  end

  def redirect_after_submission
    cookies.delete(current_build_step_cache_key)
    success_message_for_authorization_request(@authorization_request, key: submit_message_key)

    redirect_to dashboard_path
  end

  def submit_message_key
    definition_key = "authorization_request_forms.#{@authorization_request.definition.id}.submit"

    I18n.exists?(definition_key) ? definition_key : 'authorization_request_forms.submit'
  end

  def current_build_step_cache_key
    "demande_#{@authorization_request.id}_build_step"
  end
end
