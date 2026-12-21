class WalletRegistry::RequestHistory
  def initialize(authorization_request)
    @authorization_request = authorization_request
  end

  def entries
    (events + identity_checks).sort_by(&:created_at).reverse
  end

  private

  attr_reader :authorization_request

  def events
    authorization_request.events.includes(%i[authorization_request user entity]).to_a
  end

  def identity_checks
    authorization_request.wallet_identity_checks.includes(:user).to_a
  end
end
