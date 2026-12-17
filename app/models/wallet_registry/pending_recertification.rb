class WalletRegistry::PendingRecertification
  SESSION_KEY = :wallet_registry_pending_recertification
  VALIDITY = 15.minutes
  OUTCOMES_BY_FAILURE_REASON = {
    'acr_not_dirigeant' => 'not_executive',
    'identity_mismatch' => 'wrong_account',
    'siret_outside_siren' => 'wrong_organization',
    'organization_without_siren' => 'organization_without_siren',
  }.freeze

  attr_reader :authorization_request_id, :user_id, :nonce, :created_at, :outcome

  def self.issue(authorization_request:, user:, now: Time.zone.now)
    new(authorization_request_id: authorization_request.id, user_id: user.id, nonce: SecureRandom.urlsafe_base64(24), created_at: now)
  end

  def self.from_session(value)
    return if value.blank?

    new(
      authorization_request_id: value['authorization_request_id'],
      user_id: value['user_id'],
      nonce: value['nonce'],
      created_at: Time.zone.parse(value['created_at'].to_s),
      outcome: value['outcome']
    )
  end

  def initialize(authorization_request_id:, user_id:, nonce:, created_at:, outcome: nil)
    @authorization_request_id = authorization_request_id
    @user_id = user_id
    @nonce = nonce
    @created_at = created_at
    @outcome = outcome
  end

  def with_verification(succeeded:, failure_reason: nil)
    verified_outcome = succeeded ? 'certified' : OUTCOMES_BY_FAILURE_REASON.fetch(failure_reason, 'interrupted')

    self.class.new(authorization_request_id:, user_id:, nonce:, created_at:, outcome: verified_outcome)
  end

  def certified?
    outcome == 'certified'
  end

  def valid_for?(authorization_request:, user:, nonce:, now: Time.zone.now)
    authorization_request_id == authorization_request.id &&
      user_id == user.id &&
      nonce.present? &&
      ActiveSupport::SecurityUtils.secure_compare(self.nonce.to_s, nonce.to_s) &&
      created_at.present? &&
      created_at > now - VALIDITY
  end

  def to_session
    { 'authorization_request_id' => authorization_request_id, 'user_id' => user_id, 'nonce' => nonce, 'created_at' => created_at.iso8601(6), 'outcome' => outcome }
  end
end
