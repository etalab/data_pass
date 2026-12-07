module AuthorizationExtensions::WalletContacts
  extend ActiveSupport::Concern

  CONTACT_TYPES = %i[wallet_application_manager wallet_technical_contact wallet_data_protection_officer].freeze
  APPLICANT_IDENTITY_ATTRIBUTES = %w[given_name family_name email].freeze
  NAME_ATTRIBUTES = %i[family_name given_name].freeze
  CONTACT_FIELDS = [*NAME_ATTRIBUTES, :email, :phone_number].freeze
  CONTACT_PHONE_FORMAT = /\A\+?(?:[\s.()-]*\d){10,}[\s.()-]*\z/
  WORD_CHARACTER = /[\p{L}\p{N}]/

  def self.contact_title(contact_type)
    I18n.t("authorization_request_forms.registre_wallet.#{contact_type}.title")
  end

  included do
    CONTACT_TYPES.each do |contact_type|
      contact contact_type,
        validation_condition: ->(record) { record.need_complete_validation?(:wallet_contacts) },
        options: { except: %w[job_title], email_format: false }
    end

    validate :wallet_contacts_well_formatted, if: -> { need_complete_validation?(:wallet_contacts) }
  end

  def wallet_contact_of_applicant(user)
    applicant_identity = APPLICANT_IDENTITY_ATTRIBUTES.map { |attribute| comparable(user.public_send(attribute)) }

    CONTACT_TYPES.find do |contact_type|
      contact_identity = APPLICANT_IDENTITY_ATTRIBUTES.map { |attribute| comparable(public_send(:"#{contact_type}_#{attribute}")) }

      contact_identity.all?(&:present?) && contact_identity == applicant_identity
    end
  end

  private

  def wallet_contacts_well_formatted
    CONTACT_TYPES.each do |contact_type|
      NAME_ATTRIBUTES.each { |attribute| wallet_contact_name_meaningful(:"#{contact_type}_#{attribute}") }
      wallet_contact_format(contact_type, :email, AuthorizationExtensions::Wallet::Organization::EMAIL_FORMAT, :wallet_contact_email_format)
      wallet_contact_format(contact_type, :phone_number, CONTACT_PHONE_FORMAT, :wallet_contact_phone_format)
    end
  end

  def wallet_contact_name_meaningful(attribute)
    value = public_send(attribute)
    return if value.blank? || WORD_CHARACTER.match?(value)

    errors.add(attribute, :blank)
  end

  def wallet_contact_format(contact_type, field, format, error_type)
    attribute = :"#{contact_type}_#{field}"
    value = public_send(attribute)
    return if value.blank? || format.match?(value)

    errors.add(attribute, error_type, contact: AuthorizationExtensions::WalletContacts.contact_title(contact_type))
  end

  def comparable(value)
    value.to_s.strip.downcase
  end
end
