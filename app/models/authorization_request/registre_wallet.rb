class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::Wallet::Organization

  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }
end
