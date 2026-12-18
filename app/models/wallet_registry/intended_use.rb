class WalletRegistry::IntendedUse < ApplicationRecord
  PURPOSE_MIN_LENGTH = 15
  PURPOSE_MAX_LENGTH = 300
  MAX_PER_AUTHORIZATION_REQUEST = 30
  NAME_STORAGE_LIMIT = 255
  PURPOSE_STORAGE_LIMIT = 2_000
  URL_STORAGE_LIMIT = 2_000
  LETTER_OR_DIGIT = AuthorizationExtensions::Wallet::Service::LETTER_OR_DIGIT
  HTTPS_URL_FORMAT = AuthorizationExtensions::Wallet::Organization::HTTPS_URL_FORMAT

  belongs_to :authorization_request, class_name: 'AuthorizationRequest::RegistreWallet', inverse_of: :wallet_intended_uses
  has_many :requested_rulebooks, -> { order(:id) }, class_name: 'WalletRegistry::IntendedUseRulebook', inverse_of: :intended_use, dependent: :destroy

  accepts_nested_attributes_for :requested_rulebooks

  attr_readonly :identifier

  validates :name, presence: true
  validate :purpose_well_written
  validate :privacy_policy_url_well_formed
  validate :data_requested
  validate :period_valid

  before_save :follow_organization_privacy_policy

  scope :not_revoked, -> { where(revoked_at: nil) }

  def self.sanitize(value)
    AuthorizationCore::Attributes.sanitize_html(value)&.strip.presence
  end

  def requested_rulebooks_attributes=(attributes)
    super(WalletRegistry::ExistingNestedAttributes.keep(attributes, requested_rulebooks))
  end

  def name=(value)
    super(self.class.sanitize(value)&.first(NAME_STORAGE_LIMIT))
  end

  def purpose=(value)
    super(self.class.sanitize(value.to_s.gsub(/\r\n?/, "\n").presence)&.first(PURPOSE_STORAGE_LIMIT))
  end

  def privacy_policy_url=(value)
    super(value.to_s.strip.first(URL_STORAGE_LIMIT).presence)
  end

  def position
    authorization_request.active_wallet_intended_uses.index(self).to_i + 1
  end

  def display_name
    name.presence || I18n.t('wallet_registry.intended_use.unnamed', position:)
  end

  def untouched?
    [name, purpose, start_date, end_date, own_privacy_policy_url].all?(&:blank?) && active_requested_rulebooks.empty?
  end

  def default_privacy_policy_url
    authorization_request&.wallet_privacy_policy_url
  end

  def own_privacy_policy_url
    privacy_policy_url unless privacy_policy_url.blank? || privacy_policy_url == default_privacy_policy_url.to_s.strip
  end

  def effective_privacy_policy_url
    own_privacy_policy_url || default_privacy_policy_url
  end

  def revoked?
    revoked_at.present?
  end

  def revoke!
    touch(:revoked_at) unless revoked? # rubocop:disable Rails/SkipsModelValidations
  end

  def validity_end_date
    revoked_at&.to_date || end_date
  end

  def active_requested_rulebooks
    requested_rulebooks.reject(&:marked_for_destruction?)
  end

  def rulebook_for(rulebook_id)
    active_requested_rulebooks.find { |requested_rulebook| requested_rulebook.rulebook_id.to_s == rulebook_id.to_s }
  end

  def add_rulebook(rulebook)
    rulebook_for(rulebook.id) || requested_rulebooks.build(rulebook:)
  end

  def remove_rulebook(rulebook_id)
    rulebook_for(rulebook_id)&.mark_for_destruction
  end

  def credentials
    active_requested_rulebooks.flat_map(&:credentials)
  end

  def copy_formats
    active_requested_rulebooks.each(&:copy_formats)
  end

  def claim_count
    active_requested_rulebooks.sum(&:claim_count)
  end

  def rulebooks_with_claims
    active_requested_rulebooks.filter_map do |requested_rulebook|
      claims = requested_rulebook.claims
      [requested_rulebook, claims] if claims.any?
    end
  end

  private

  def follow_organization_privacy_policy
    self.privacy_policy_url = own_privacy_policy_url
  end

  def purpose_well_written
    text = purpose.to_s
    return errors.add(:purpose, :blank) if text.blank?
    return errors.add(:purpose, :too_long, count: text.length) if text.length > PURPOSE_MAX_LENGTH

    errors.add(:purpose, :too_short) if text.length < PURPOSE_MIN_LENGTH || !LETTER_OR_DIGIT.match?(text)
  end

  def privacy_policy_url_well_formed
    url = effective_privacy_policy_url.to_s
    return errors.add(:privacy_policy_url, :blank) if url.blank?

    errors.add(:privacy_policy_url, :https_format) unless HTTPS_URL_FORMAT.match?(url)
  end

  def data_requested
    return errors.add(:requested_rulebooks, :blank) if active_requested_rulebooks.empty?

    active_requested_rulebooks.filter_map(&:missing_claims_error).each do |error|
      errors.import(error, attribute: :'requested_rulebooks.requested_claims')
    end
  end

  def period_valid
    return errors.add(:start_date, :blank) if start_date.nil?
    return errors.add(:start_date, :past) if start_date < Date.current

    errors.add(:end_date, :before_start_date) if end_date && end_date <= start_date
  end
end
