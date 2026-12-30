class SessionsController < ApplicationController
  include Authentication
  include ProConnectDirigeantJourney

  class AuthenticationFailedError < StandardError; end

  allow_unauthenticated_access only: %i[create failure]

  rescue_from AuthenticationFailedError, with: :reject_failed_authentication

  def create
    if mon_compte_pro_connect?
      create_from_mon_compte_pro
    else
      create_from_proconnect
    end
  end

  def failure
    return redirect_dirigeant_verification_failure if params[:strategy] == 'proconnect_dirigeant'

    return redirect_with_proconnect_level_error(params[:origin]) if proconnect_refusal?

    redirect_to_sign_in_with_error(t('sessions.failure.title'))
  end

  def destroy
    @current_identity_federator = current_identity_federator

    sign_out

    redirect_to signout_url(@current_identity_federator), allow_other_host: true
  end

  private

  def create_from_mon_compte_pro
    return reject_mon_compte_pro_organization_change unless mon_compte_pro_organization_change_allowed?

    ensure_not_banned!(current_user)

    change_current_organization
  end

  def mon_compte_pro_organization_change_allowed?
    user_signed_in? &&
      current_identity_federator == 'proconnect' &&
      current_user.email.casecmp?(mon_compte_pro_email.to_s)
  end

  def mon_compte_pro_email
    request.env['omniauth.auth'].dig('info', 'email')
  end

  def reject_mon_compte_pro_organization_change
    report_mon_compte_pro_organization_change_rejected

    redirect_to_sign_in_with_error(t('sessions.mon_compte_pro_organization_change_rejected.title'))
  end

  def report_mon_compte_pro_organization_change_rejected
    Sentry.capture_message(
      'MonComptePro organization change rejected: no matching ProConnect session',
      level: :warning,
      extra: {
        signed_in: user_signed_in?,
        identity_federator: current_identity_federator
      }
    )
  end

  def create_from_proconnect
    return reject_sign_in_below_required_level unless required_level_reached?

    organizer = authenticate_user

    return start_dirigeant_verification(organizer.organization) if dirigeant_journey?

    user = organizer.user

    if user.current_identity_provider.choose_organization_on_sign_in?
      redirect_to user_organizations_path
    else
      post_sign_in
    end
  end

  def proconnect_refusal?
    params[:strategy] == 'proconnect' && params[:message] == 'proconnect_refusal'
  end

  def redirect_with_proconnect_level_error(origin)
    flash[:proconnect_level_required] = true
    redirect_to local_return_path(origin) || sign_in_path
  end

  def required_level_reached?
    OmniAuth::Strategies::DataPassProconnect::REQUIRED_ACR_VALUES.include?(proconnect_acr)
  end

  def proconnect_acr
    request.env['omniauth.auth'].dig('extra', 'acr')
  end

  def reject_sign_in_below_required_level
    report_sign_in_below_required_level

    redirect_with_proconnect_level_error(sign_in_origin)
  end

  def report_sign_in_below_required_level
    Sentry.capture_message(
      'ProConnect sign in rejected: acr is below the required level',
      level: :error,
      extra: {
        acr: proconnect_acr,
        identity_provider_uid: request.env['omniauth.auth'].dig('extra', 'raw_info', 'idp_id')
      }
    )
  end

  def mon_compte_pro_connect?
    params[:provider] == 'mon_compte_pro'
  end

  def authenticate_user
    sign_out if user_signed_in?

    organizer = AuthenticateUserThroughProConnect.call(pro_connect_omniauth_payload: request.env['omniauth.auth'])

    reject_authentication(organizer, 'proconnect') if organizer.failure?

    ensure_not_banned!(organizer.user)

    sign_in(organizer.user, identity_federator: 'proconnect', identity_provider_uid: organizer.identity_provider_uid)

    organizer
  end

  def reject_authentication(organizer, identity_federator)
    Sentry.capture_message(
      'Authentication failed',
      level: :warning,
      extra: { identity_federator:, error: organizer.error }
    )

    raise AuthenticationFailedError, failure_message_key(organizer)
  end

  def failure_message_key(organizer)
    failure_error_key(organizer.error) == :user_email_mismatch ? 'email_mismatch' : 'generic'
  end

  def failure_error_key(error)
    error.is_a?(Hash) ? error[:key] : error
  end

  def reject_failed_authentication(error)
    redirect_to_sign_in_with_error(
      t("sessions.authenticate_user.errors.#{error.message}.title"),
      description: t("sessions.authenticate_user.errors.#{error.message}.description", support_email: t('mailer.shared.support.email')),
      link: proconnect_logout_link
    )
  end

  def proconnect_logout_link
    { 'label' => t('sessions.authenticate_user.proconnect_logout'), 'url' => proconnect_signout_url, 'same_tab' => true }
  end

  def post_sign_in
    success_message(title: t('sessions.authenticate_user.success.title'))

    redirect_to redirect_to_after_sign_in
  end

  def change_current_organization
    ChangeCurrentOrganizationThroughMonComptePro.call(
      user: current_user,
      mon_compte_pro_omniauth_payload: request.env['omniauth.auth'],
    )

    success_message(
      title: t('sessions.change_current_organization.success.title'),
      description: t('sessions.change_current_organization.success.description', organization_name: current_organization.name, organization_siret: current_organization.siret),
    )

    redirect_to after_prompt_path
  end

  def after_prompt_path
    request.env['omniauth.origin'] || root_path
  end

  def after_logout_url
    root_url.sub(%r{/$}, '')
  end

  def signout_url(current_identity_federator)
    case current_identity_federator
    when 'mon_compte_pro'
      mon_compte_pro_signout_url
    else
      proconnect_signout_url
    end
  end

  def proconnect_signout_url
    '/auth/proconnect/logout'
  end

  def mon_compte_pro_signout_url
    "#{Rails.application.credentials.mon_compte_pro_url}/oauth/logout?post_logout_redirect_uri=#{after_logout_url}&client_id=#{mon_compte_pro_api_gouv_client_id}"
  end

  def mon_compte_pro_api_gouv_client_id
    Rails.application.credentials.mon_compte_pro_client_id
  end

  def redirect_to_after_sign_in
    session.delete(:return_to_after_sign_in) || after_sign_in_path
  end
end
