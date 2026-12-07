class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }
end
