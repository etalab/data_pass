class ContactDefinition
  attr_reader :type, :options

  EXCLUDED_FROM_APPLICANT_DATA_TYPES = %i[responsable_traitement delegue_protection_donnees].freeze

  def initialize(type, options = {})
    @type = type
    @options = options
  end

  def required_personal_email?
    options.fetch(:required_personal_email, false)
  end

  def excluded_attributes
    Array(options.fetch(:except, [])).map(&:to_s)
  end

  def optional_attributes
    Array(options.fetch(:optional, [])).map(&:to_s)
  end

  def required_attribute?(attribute)
    !attribute.in?(excluded_attributes + optional_attributes)
  end

  def email_format
    options.fetch(:email_format, { with: URI::MailTo::EMAIL_REGEXP })
  end

  def fill_data_with_applicant_data?
    options.fetch(:fillable_with_applicant_data) do
      !type.in?(EXCLUDED_FROM_APPLICANT_DATA_TYPES)
    end
  end
end
