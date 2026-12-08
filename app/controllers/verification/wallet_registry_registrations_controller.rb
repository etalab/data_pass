class Verification::WalletRegistryRegistrationsController < AuthenticatedUserController
  include WalletRegistryRequestPage

  layout 'application'

  helper AuthorizationRequestsHelpers

  def create
    authorize %i[verification wallet_registry], :register?

    @authorization_request = AuthorizationRequest::RegistreWallet.submitted_at_least_once.find(params.expect(:wallet_registry_request_id))
    organizer = RegisterWalletOrganization.call(authorization_request: @authorization_request, user: current_user)

    if organizer.success?
      redirect_after_registration(@authorization_request)
    else
      render_page_with_error(@authorization_request, organizer.error[:key])
    end
  end

  private

  def redirect_after_registration(authorization_request)
    success_message(title: t('verification.wallet_registry_registrations.create.success.title', organization_name: authorization_request.organization.name, service_name: authorization_request.name))

    redirect_to verification_wallet_registry_request_path(authorization_request, onglet: 'verification'), status: :see_other
  end

  def render_page_with_error(authorization_request, error_key)
    error_message(title: t('verification.wallet_registry_registrations.create.error.title'), description: registration_error_description(error_key))
    prepare_wallet_registry_request_page(authorization_request.reload, selected_tab: :verification)

    render 'verification/wallet_registry_requests/show', status: :unprocessable_content
  end

  def registration_error_description(error_key)
    if error_key == :trigger_event_failed
      t('verification.wallet_registry_registrations.create.error.transition_failed_description')
    else
      t('verification.wallet_registry_registrations.create.error.description')
    end
  end

  def model_to_track_for_impersonation
    @authorization_request
  end
end
