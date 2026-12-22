class Verification::WalletRegistryRequestsController < AuthenticatedUserController
  layout 'application'

  helper AuthorizationRequestsHelpers

  def show
    authorize %i[verification wallet_registry]

    @authorization_request = AuthorizationRequest::RegistreWallet.submitted_at_least_once.find(params.expect(:id)).decorate
    @events = @authorization_request.events.includes(%i[authorization_request user entity]).reorder(created_at: :desc)
  end
end
