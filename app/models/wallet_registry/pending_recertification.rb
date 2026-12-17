class WalletRegistry::PendingRecertification < Data.define(:authorization_request_id, :organization_id, :user_id, :nonce, :created_at, :outcome)
  SESSION_KEY = :wallet_registry_pending_recertification
  VALIDITY = 15.minutes
  OUTCOMES_BY_FAILURE_REASON = {
    'acr_not_dirigeant' => 'not_executive',
    'identity_mismatch' => 'wrong_account',
    'siret_outside_siren' => 'wrong_organization',
    'organization_without_siren' => 'organization_without_siren',
  }.freeze

  def self.issue(authorization_request:, user:, now: Time.zone.now)
    new(authorization_request_id: authorization_request.id, organization_id: authorization_request.organization_id, user_id: user.id, nonce: SecureRandom.urlsafe_base64(24), created_at: now)
  end

  def self.from_session(value)
    return if value.blank?

    new(**value.symbolize_keys.slice(*members), created_at: Time.zone.parse(value['created_at'].to_s))
  end

  def initialize(outcome: nil, **)
    super
  end

  def with_verification(organization:, succeeded:, failure_reason: nil)
    with(outcome: verified_outcome(organization, succeeded, failure_reason))
  end

  def certified?
    outcome == 'certified'
  end

  def valid_for?(authorization_request:, user:, nonce:, now: Time.zone.now)
    issued_for?(authorization_request, user) &&
      nonce.present? &&
      ActiveSupport::SecurityUtils.secure_compare(self.nonce.to_s, nonce.to_s) &&
      created_at.present? &&
      created_at > now - VALIDITY
  end

  def to_session
    to_h.transform_keys(&:to_s).merge('created_at' => created_at.iso8601(6))
  end

  private

  def issued_for?(authorization_request, user)
    authorization_request_id == authorization_request.id &&
      organization_id == authorization_request.organization_id &&
      user_id == user.id
  end

  def verified_outcome(organization, succeeded, failure_reason)
    return 'wrong_organization' unless organization_id.present? && organization&.id == organization_id
    return 'certified' if succeeded

    OUTCOMES_BY_FAILURE_REASON.fetch(failure_reason, 'interrupted')
  end
end
