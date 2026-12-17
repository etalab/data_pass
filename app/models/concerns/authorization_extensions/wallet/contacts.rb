module AuthorizationExtensions::Wallet::Contacts
  extend ActiveSupport::Concern

  CONTACT_TYPES = %i[wallet_application_manager contact_technique delegue_protection_donnees].freeze
  APPLICANT_IDENTITY_ATTRIBUTES = %w[given_name family_name email].freeze
  NAME_ATTRIBUTES = %i[family_name given_name].freeze
  CONTACT_FIELDS = [*NAME_ATTRIBUTES, :email, :phone_number].freeze
  OPTIONAL_FIELDS = { delegue_protection_donnees: %w[phone_number] }.freeze
  CONTACT_PHONE_FORMAT = /\A\+?(?:[\s.()-]*\d){10,}[\s.()-]*\z/
  WORD_CHARACTER = /[\p{L}\p{N}]/

  included do
    CONTACT_TYPES.each do |contact_type|
      contact contact_type,
        validation_condition: ->(record) { record.need_complete_validation?(:wallet_contacts) },
        options: { except: %w[job_title], optional: OPTIONAL_FIELDS.fetch(contact_type, []), email_format: false, fillable_with_applicant_data: true }
    end

    before_validation :normalize_wallet_contact_phone_numbers
    validate :wallet_contacts_well_formatted, if: -> { need_complete_validation?(:wallet_contacts) }
  end

  def skip_data_protection_officer_informed_check_box?
    true
  end

  private

  def normalize_wallet_contact_phone_numbers
    CONTACT_TYPES.each do |contact_type|
      phone_number = public_send(:"#{contact_type}_phone_number")
      public_send(:"#{contact_type}_phone_number=", phone_number.squish) if phone_number.present?
    end
  end

  def wallet_contacts_well_formatted
    CONTACT_TYPES.each { |contact_type| wallet_contact_well_formatted(contact_type) }
  end

  def wallet_contact_well_formatted(contact_type)
    NAME_ATTRIBUTES.each { |attribute| wallet_contact_name_meaningful(:"#{contact_type}_#{attribute}") }
    wallet_contact_format(:"#{contact_type}_email", AuthorizationExtensions::Wallet::Organization::EMAIL_FORMAT, :wallet_contact_email_format)
    wallet_contact_format(:"#{contact_type}_phone_number", CONTACT_PHONE_FORMAT, :wallet_contact_phone_format)
  end

  def wallet_contact_name_meaningful(attribute)
    value = public_send(attribute)
    return if value.blank? || WORD_CHARACTER.match?(value)

    errors.add(attribute, :blank)
  end

  def wallet_contact_format(attribute, format, error_type)
    value = public_send(attribute)
    return if value.blank? || format.match?(value)

    errors.add(attribute, error_type)
  end
end
