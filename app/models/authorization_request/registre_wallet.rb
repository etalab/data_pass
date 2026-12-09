class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::Wallet::Organization
  include AuthorizationExtensions::WalletService

  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }

  def name
    wallet_service_name.presence || super
  end
end
