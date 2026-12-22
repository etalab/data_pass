class WalletRegistry::IdentityCheck < ApplicationRecord
  POINTS = WalletRegistry::IdentityVerification::ANNEX_NUMBERS.keys.map(&:to_s).freeze
  RESULTS = %w[conforming non_conforming].freeze

  belongs_to :authorization_request, class_name: 'AuthorizationRequest::RegistreWallet', inverse_of: :wallet_identity_checks
  belongs_to :user

  validates :point, inclusion: { in: POINTS }
  validates :result, inclusion: { in: RESULTS }
  validates :reason, presence: true, if: :non_conforming?
  validate :verification_open
  validate :value_unchanged_since_display, if: -> { authorization_request&.submitted? && POINTS.include?(point) }

  before_validation :forget_reason, unless: :non_conforming?

  def self.latest_by_point(authorization_request)
    where(authorization_request:)
      .order(:created_at, :id)
      .index_by(&:point)
  end

  def non_conforming?
    result == 'non_conforming'
  end

  def conforming?
    result == 'conforming'
  end

  private

  def forget_reason
    self.reason = nil
  end

  def value_unchanged_since_display
    return if fingerprint == WalletRegistry::IdentityVerification.new(authorization_request).point_for(point).fingerprint

    self.result = nil
    errors.add(:result, :value_changed_since_display)
  end

  def verification_open
    return if authorization_request.nil? || authorization_request.submitted?

    errors.add(:authorization_request, :wallet_verification_closed)
  end
end
