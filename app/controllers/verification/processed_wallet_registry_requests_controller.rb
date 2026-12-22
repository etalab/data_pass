class Verification::ProcessedWalletRegistryRequestsController < AuthenticatedUserController
  helper InstructionDashboardHelper

  def show
    authorize %i[verification wallet_registry]

    @authorization_requests = AuthorizationRequest::RegistreWallet.processed.includes(:organization).to_a.map(&:decorate)
  end
end
