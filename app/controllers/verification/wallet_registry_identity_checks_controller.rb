class Verification::WalletRegistryIdentityChecksController < AuthenticatedUserController
  include WalletRegistryRequestPage

  layout 'application'

  helper AuthorizationRequestsHelpers

  def create
    authorize %i[verification wallet_registry], :check_identity?

    @authorization_request = AuthorizationRequest::RegistreWallet.submitted_at_least_once.find(params.expect(:wallet_registry_request_id))
    organizer = record_identity_check

    respond_to do |format|
      format.turbo_stream { render status: organizer.success? ? :ok : :unprocessable_content }
      format.html { organizer.success? ? redirect_to_point : render_page_with_errors }
    end
  end

  private

  def record_identity_check
    organizer = RecordWalletIdentityCheck.call(authorization_request: @authorization_request, user: current_user, identity_check_params:)
    @identity_check = organizer.wallet_identity_check
    @tab = WalletRegistry::VerificationTab.new(@authorization_request, step: @identity_check.point, rejected_check: (@identity_check unless @identity_check.persisted?))
    @history_entries = WalletRegistry::RequestHistory.new(@authorization_request).entries
    organizer
  end

  def identity_check_params
    params.expect(identity_check: %i[point result reason fingerprint])
  end

  def redirect_to_point
    redirect_to verification_wallet_registry_request_path(@authorization_request, onglet: 'verification', etape: @identity_check.point)
  end

  def render_page_with_errors
    error_message_for(@identity_check, title: t('verification.wallet_registry_identity_checks.create.error.title'))
    prepare_wallet_registry_request_page(@authorization_request, selected_tab: :verification, step: @identity_check.point, rejected_check: @identity_check)

    render 'verification/wallet_registry_requests/show', status: :unprocessable_content
  end

  def model_to_track_for_impersonation
    @authorization_request
  end
end
