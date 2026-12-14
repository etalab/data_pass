class AuthorizationRequestForms::IdentityRefreshesController < AuthorizationRequestFormsController
  before_action :extract_authorization_request, only: :create

  rate_limit to: 5, within: 1.minute, only: :create, with: :refuse_too_many_attempts

  def create
    authorize @authorization_request, :refresh_identity?

    identity_situation_before = identity_situation
    @identity_refreshed = refresh_identity.success?

    if identity_situation == identity_situation_before
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_with_refresh_result }
      end
    else
      redirect_with_refresh_result(announce_failure: false)
    end
  end

  private

  def refuse_too_many_attempts
    warning_message(title: t('authorization_request_forms.identity_refreshes.create.too_many_attempts.title'), description: t('authorization_request_forms.identity_refreshes.create.too_many_attempts.description'))

    redirect_back_or_to root_path, status: :see_other
  end

  def identity_situation
    [@authorization_request.identity_state, @authorization_request.identity_address.present?]
  end

  def refresh_identity
    RefreshAuthorizationRequestIdentity.call(authorization_request: @authorization_request.object)
  end

  def redirect_with_refresh_result(announce_failure: true)
    if @identity_refreshed
      success_message(title: t('authorization_request_forms.identity_refreshes.create.success.title'))
    elsif announce_failure
      warning_message(title: t('authorization_request_forms.identity_refreshes.create.unavailable.title'), description: t('authorization_request_forms.identity_refreshes.create.unavailable.description', support_email: @authorization_request.definition.support_email))
    end

    redirect_back_or_to summary_authorization_request_form_path(form_uid: @authorization_request.form_uid, id: @authorization_request.id), status: :see_other
  end

  def extract_authorization_request
    @authorization_request = authorization_request_class.find(params.expect(:authorization_request_id)).decorate
  end
end
