class WalletRegistry::IdentityCheck < ApplicationRecord
  POINTS = %w[legal_name service_name siren address website country_code public_sector entitlement].freeze
  RESULTS = %w[conforming non_conforming].freeze

  belongs_to :authorization_request, class_name: 'AuthorizationRequest::RegistreWallet', inverse_of: :wallet_identity_checks
  belongs_to :user

  validates :point, inclusion: { in: POINTS }
  validates :result, inclusion: { in: RESULTS }
  validates :reason, presence: true, if: :non_conforming?
  validate :verification_open

  before_validation :forget_reason, unless: :non_conforming?

  def self.latest_by_point(authorization_request)
    where(authorization_request:, created_at: authorization_request.last_submitted_at..)
      .order(:created_at, :id)
      .index_by(&:point)
  end

  def non_conforming?
    result == 'non_conforming'
  end

  def conforming?
    result == 'conforming'
  end

  def history_summary_texts
    {
      point_label: I18n.t("molecules.wallet_registry.identity_point_component.labels.#{point}"),
      result_label: I18n.t("instruction.authorization_request_events.authorization_request_event.wallet_identity_check.results.#{result}")
    }
  end

  private

  def forget_reason
    self.reason = nil
  end

  def verification_open
    return if authorization_request.nil? || authorization_request.submitted?

    errors.add(:authorization_request, :wallet_verification_closed)
  end
end
