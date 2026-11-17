class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::Wallet::Organization
  include AuthorizationExtensions::WalletService

  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }
end
