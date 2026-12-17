class StartWalletExecutiveRecertification < ApplicationOrganizer
  before do
    context.authorization_request_params ||= ActionController::Parameters.new
    context.save_context = :submit
    context.authorization_request.wallet_executive_recertification = :awaited
  end

  organize AssignParamsToAuthorizationRequest

  after do
    context.authorization_request.save!(validate: false)
    context.pending_recertification = WalletRegistry::PendingRecertification.issue(authorization_request: context.authorization_request, user: context.user)
  end
end
