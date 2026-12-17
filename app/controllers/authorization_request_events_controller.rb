class AuthorizationRequestEventsController < AuthenticatedUserController
  include AuthorizationOrRequestContext
  include WalletRegistrationRedirection

  def index
    authorize authorization_or_request, :events?
    return if redirect_to_wallet_registration(@authorization)

    @events = @authorization_request.events.includes(%i[authorization_request user entity]).order(created_at: :desc)
  end

  private

  def authorization_or_request
    @authorization || @authorization_request
  end
end
