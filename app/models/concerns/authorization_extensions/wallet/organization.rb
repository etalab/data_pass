module AuthorizationExtensions::Wallet::Organization
  extend ActiveSupport::Concern

  HTTPS_URL_FORMAT = %r{\Ahttps://[^\s/.]+(\.[^\s/.]+)+(/\S*)?\z}
  EMAIL_FORMAT = /\A[^\s@]+@[^\s@]+\.[a-zA-Z]{2,}\z/
  SUPPORT_CHANNELS = %i[wallet_support_url wallet_support_email wallet_support_phone].freeze
  NATIONAL_PREFIX_AFTER_COUNTRY_CODE = /(\+\d{1,3})\s*\(\s*0\s*\)/
  INDIVIDUAL_ENTREPRENEUR_CATEGORY_CODE = '1000'.freeze

  included do
    include AuthorizationExtensions::OrganizationIdentity

    add_attribute :wallet_privacy_policy_url
    add_attribute :wallet_website_url
    add_attribute :wallet_support_url
    add_attribute :wallet_support_email
    add_attribute :wallet_support_phone
    add_attribute :wallet_not_registered_elsewhere, type: :boolean

    before_validation :normalize_wallet_support_phone, prepend: true

    with_options if: -> { need_complete_validation?(:wallet_organization) } do
      validates :wallet_privacy_policy_url, presence: true
      validates :wallet_privacy_policy_url, :wallet_website_url, :wallet_support_url, format: { with: HTTPS_URL_FORMAT, message: :wallet_https_format }, allow_blank: true
      validates :wallet_support_email, format: { with: EMAIL_FORMAT, message: :wallet_email_format }, allow_blank: true
      validates :wallet_support_phone, french_phone_number: true
      validate :wallet_support_channel_present
      validates :wallet_not_registered_elsewhere, acceptance: { accept: [true, 'true', '1'] }
    end

    validate :wallet_identity_loaded, on: :submit
    validate :wallet_identity_address_present, on: :submit
  end

  def wallet_identity_state
    IdentitySources::Sirene::STATES.include?(identity_state) ? identity_state.to_sym : :sirene_unavailable
  end

  def wallet_organization_name
    identity_legal_name.presence ||
      organization.denomination.presence ||
      I18n.t('authorization_request_forms.registre_wallet.summary.organization_fallback')
  end

  def wallet_siret
    identity_siret.presence || organization.siret
  end

  def wallet_siren
    identity_siren.presence || wallet_siret.to_s.first(9)
  end

  def wallet_identity_address_missing?
    identity_retrieved? && identity_address.blank?
  end

  def wallet_identity_retry_needed?
    wallet_identity_retry_reason.present?
  end

  def wallet_identity_retry_reason
    return :address_missing if wallet_identity_address_missing?

    :sirene_unavailable if wallet_identity_state == :sirene_unavailable
  end

  def wallet_publishable_address
    identity_address if wallet_identity_state == :sirene && !wallet_individual_entrepreneur?
  end

  def wallet_individual_entrepreneur?
    identity_legal_category_code == INDIVIDUAL_ENTREPRENEUR_CATEGORY_CODE
  end

  def wallet_public_sector?
    identity_public_sector == 'true'
  end

  def wallet_executive_check_applies?
    wallet_submission_rules.executive_reconnection_required? && FeatureFlag.enabled?(:proconnect_dirigeant)
  end

  def wallet_certified_executive?(user)
    user.organizations_users.certified_dirigeant.exists?(organization:)
  end

  def wallet_commitment_label
    scope = 'authorization_request_forms.registre_wallet.wallet_not_registered_elsewhere'

    return I18n.t("#{scope}.label_unknown_name") if identity_legal_name.blank?

    I18n.t("#{scope}.label", organization_name: identity_legal_name)
  end

  def applicant_capacity(executive_certified: nil)
    return :public_agent if wallet_public_sector?
    return :unknown if executive_certified.nil?

    executive_certified ? :executive : :executive_verification_required
  end

  def wallet_support
    SUPPORT_CHANNELS.map { |channel| public_send(channel) }.compact_blank
  end

  private

  def wallet_identity_loaded
    errors.add(:identity_state, :wallet_identity_pending) if identity_pending?
  end

  def wallet_identity_address_present
    errors.add(:identity_address, :wallet_identity_address_missing) if wallet_identity_address_missing?
  end

  def wallet_support_channel_present
    return if wallet_support.any?

    errors.add(:wallet_support_url, :wallet_support_channel_missing)
  end

  def normalize_wallet_support_phone
    return if wallet_support_phone.blank?

    self.wallet_support_phone = wallet_support_phone
      .gsub(NATIONAL_PREFIX_AFTER_COUNTRY_CODE, '\1 ')
      .delete('()')
      .squish
  end
end
