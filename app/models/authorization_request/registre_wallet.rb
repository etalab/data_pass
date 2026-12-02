class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  scope :submitted_at_least_once, -> { where.not(last_submitted_at: nil) }
  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }
end
