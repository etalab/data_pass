class Verification::WalletRegistryRequestsController < AuthenticatedUserController
  include WalletRegistryRequestPage

  layout 'application'

  helper AuthorizationRequestsHelpers

  def show
    authorize %i[verification wallet_registry]

    authorization_request = AuthorizationRequest::RegistreWallet.submitted_at_least_once.find(params.expect(:id))
    prepare_wallet_registry_request_page(authorization_request, selected_tab: params[:onglet], step: params[:etape])
  end
end
