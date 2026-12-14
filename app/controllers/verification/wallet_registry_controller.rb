class Verification::WalletRegistryController < AuthenticatedUserController
  helper InstructionDashboardHelper

  def show
    authorize %i[verification wallet_registry]

    @authorization_requests = AuthorizationRequest::RegistreWallet.awaiting_verification.includes(:organization).decorate
  end
end
