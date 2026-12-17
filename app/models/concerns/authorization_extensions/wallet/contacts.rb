module AuthorizationExtensions::Wallet::Contacts
  extend ActiveSupport::Concern

  CONTACT_TYPES = %i[responsable_application contact_technique delegue_protection_donnees].freeze
  APPLICANT_IDENTITY_ATTRIBUTES = %w[given_name family_name email].freeze
  NAME_ATTRIBUTES = %i[family_name given_name].freeze
  DISPLAYED_ATTRIBUTES = [*NAME_ATTRIBUTES, :email, :phone_number].freeze
  OPTIONAL_ATTRIBUTES = { delegue_protection_donnees: %w[phone_number] }.freeze
  INTERNATIONAL_PHONE_FORMAT = /\A\+?(?:[\s.()-]*\d){10,}[\s.()-]*\z/
  EMAIL_FORMAT_RULE = { with: AuthorizationExtensions::Wallet::Organization::EMAIL_FORMAT, message: :wallet_contact_email_format, allow_blank: true }.freeze

  included do
    CONTACT_TYPES.each do |contact_type|
      contact contact_type,
        validation_condition: ->(record) { record.need_complete_validation?(:wallet_contacts) },
        options: { except: %w[job_title], optional: OPTIONAL_ATTRIBUTES.fetch(contact_type, []), email_format: EMAIL_FORMAT_RULE, fillable_with_applicant_data: true }
    end

    before_validation :normalize_wallet_contact_phone_numbers

    with_options if: -> { need_complete_validation?(:wallet_contacts) }, allow_blank: true do
      CONTACT_TYPES.each do |contact_type|
        validates(*NAME_ATTRIBUTES.map { |attribute| :"#{contact_type}_#{attribute}" }, format: { with: AuthorizationExtensions::Wallet::Service::LETTER_OR_DIGIT, message: :blank })
        validates :"#{contact_type}_phone_number", format: { with: INTERNATIONAL_PHONE_FORMAT, message: :wallet_contact_phone_format }
      end
    end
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
end
