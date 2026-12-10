module AuthorizationExtensions::Wallet::Service
  extend ActiveSupport::Concern

  SERVICE_NAME_MAX_LENGTH = 50
  SERVICE_DESCRIPTION_MIN_LENGTH = 15
  SERVICE_IDENTIFIER_FORMAT = /\A[a-z0-9]+(-[a-z0-9]+)*\z/
  LETTER_OR_DIGIT = /[\p{L}\p{N}]/
  ENTITLEMENT = 'Service_Provider'.freeze

  def self.propose_identifier(name)
    I18n.transliterate(name.to_s.downcase)
      .gsub(/[^a-z0-9]+/, '-')
      .gsub(/\A-+|-+\z/, '')
  end

  included do
    add_attribute :wallet_service_name
    add_attribute :wallet_service_identifier
    add_attribute :wallet_service_description
    add_documents :wallet_service_name_proof, content_type: ['application/pdf', 'image/png', 'image/jpeg'], size: { less_than: 10.megabytes }, limit: { max: 1 }

    before_validation :propose_wallet_service_identifier

    with_options if: -> { need_complete_validation?(:wallet_service) } do
      validates :wallet_service_name, presence: true
      validates :wallet_service_identifier, presence: true
      validates :wallet_service_identifier, format: { with: SERVICE_IDENTIFIER_FORMAT, message: :wallet_service_identifier_format }, allow_blank: true
      validates :wallet_service_description, presence: true
      validate :wallet_service_name_short_enough
      validate :wallet_service_description_meaningful
      validate :wallet_service_name_proof_attached
    end

    validate :wallet_service_identifier_available, if: -> { filling? && need_complete_validation?(:wallet_service) }
  end

  def wallet_entitlement
    ENTITLEMENT
  end

  def wallet_service_name_sirene_kind
    IdentitySources::SireneNames.new(organization).matching_kind(wallet_service_name)
  end

  def wallet_service_identifier_proposed?
    @wallet_service_identifier_proposed == true
  end

  def wallet_service_name_proof_required?
    IdentitySources::SireneNames.normalize(wallet_service_name).present? && wallet_service_name_sirene_kind.nil?
  end

  def wallet_service_name_proof_reason
    wallet_identity_state == :sirene_unavailable ? :sirene_unavailable : :no_sirene_match
  end

  private

  def propose_wallet_service_identifier
    return if wallet_service_name.blank?
    return unless wallet_service_identifier.blank? || wallet_service_identifier_proposed_from_former_name?

    self.wallet_service_identifier = AuthorizationExtensions::Wallet::Service.propose_identifier(wallet_service_name)
    @wallet_service_identifier_proposed = true
  end

  def wallet_service_identifier_proposed_from_former_name?
    wallet_service_name_changed? &&
      wallet_service_identifier == AuthorizationExtensions::Wallet::Service.propose_identifier(wallet_service_name_was)
  end

  def wallet_service_name_proof_attached
    return unless wallet_service_name_proof_required?
    return if wallet_service_name_proof.attached?

    errors.add(:wallet_service_name_proof, :wallet_service_name_proof_missing)
  end

  def wallet_service_name_short_enough
    return if wallet_service_name.blank? || wallet_service_name.length <= SERVICE_NAME_MAX_LENGTH

    errors.add(:wallet_service_name, :wallet_service_name_too_long, count: wallet_service_name.length)
  end

  def wallet_service_description_meaningful
    return if wallet_service_description.blank?
    return if wallet_service_description.strip.length >= SERVICE_DESCRIPTION_MIN_LENGTH && LETTER_OR_DIGIT.match?(wallet_service_description)

    errors.add(:wallet_service_description, :wallet_service_description_too_short)
  end

  def wallet_service_identifier_available
    return if wallet_service_identifier.blank?
    return unless WalletServiceIdentifierConflictsQuery.new(self).perform.exists?

    errors.add(:wallet_service_identifier, :wallet_service_identifier_taken)
  end
end
