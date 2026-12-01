class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::WalletOrganization

  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }
end
