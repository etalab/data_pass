class Organisms::WalletRegistry::FormBodyComponent < ApplicationComponent
  FORMAT_MESSAGES_SCOPE = 'activerecord.errors.models.authorization_request/registre_wallet.attributes'.freeze
  INTENDED_USE_FORMAT_MESSAGES_SCOPE = 'activerecord.errors.models.wallet_registry/intended_use.attributes'.freeze

  def initialize(authorization_request:, form:, current_step:, wizard_step:, autosave:)
    @authorization_request = authorization_request
    @form = form
    @current_step = current_step
    @wizard_step = wizard_step
    @autosave = autosave
  end

  private

  attr_reader :authorization_request, :form, :current_step

  def wizard_step?
    @wizard_step
  end

  def autosave?
    @autosave && wizard_step? && authorization_request.persisted?
  end

  def body_data
    return { controller: 'field-format', field_format_rules_value: field_format_rules } unless autosave?

    {
      controller: 'autosave field-format',
      field_format_rules_value: field_format_rules,
      autosave_url_value: helpers.authorization_request_form_autosave_path(form_uid: authorization_request.form_uid, authorization_request_id: authorization_request.id, step: current_step),
      autosave_status_id_value: 'wallet-saved-at',
      autosave_failure_message_value: t('authorization_request_forms.registre_wallet.autosave_failed'),
    }
  end

  def flash_alerts?
    !helpers.show_authorization_request_tabs?(authorization_request)
  end

  def flash_kinds
    authorization_request.errors.any? ? %i[info success warning] : %i[error info success warning]
  end

  def step_position
    steps = authorization_request.form.steps.pluck(:name)

    { current: steps.index(current_step.to_s).to_i + 1, total: steps.size }
  end

  def first_step?
    step_position[:current] == 1
  end

  def error_field_ids
    {
      wallet_support: form.field_id(:wallet_support_url),
      identity_state: 'wallet-identity-refresh',
      identity_address: 'wallet-identity-refresh',
      wallet_intended_uses: 'wallet-add-intended-use'
    }
  end

  def field_format_rules
    {
      https_url: field_format_rule([AuthorizationExtensions::Wallet::Organization::HTTPS_URL_FORMAT], 'wallet_website_url.wallet_https_format'),
      email: field_format_rule([AuthorizationExtensions::Wallet::Organization::EMAIL_FORMAT], 'wallet_support_email.wallet_email_format'),
      french_phone: field_format_rule(FrenchPhoneNumberValidator::FRENCH_PHONE_FORMATS, 'wallet_support_phone.invalid_french_phone_format'),
      contact_name: { pattern: AuthorizationExtensions::Wallet::Service::LETTER_OR_DIGIT.source, flags: 'u' },
      international_phone: field_format_rule([AuthorizationExtensions::Wallet::Contacts::INTERNATIONAL_PHONE_FORMAT], 'contact_technique_phone_number.wallet_contact_phone_format'),
      max_length: { message: t("#{FORMAT_MESSAGES_SCOPE}.wallet_service_name.wallet_service_name_too_long", count: '__count__') },
      service_identifier: field_format_rule([Wallet::ServiceIdentifier::FORMAT], 'wallet_service_identifier.wallet_service_identifier_format'),
      service_description: service_description_rule,
      purpose: purpose_rule,
      date_not_past: { message: t("#{INTENDED_USE_FORMAT_MESSAGES_SCOPE}.start_date.past") },
      date_after: { message: t("#{INTENDED_USE_FORMAT_MESSAGES_SCOPE}.end_date.before_start_date") },
    }.to_json
  end

  def field_format_rule(formats, message_key)
    { pattern: formats.map { |format| javascript_source(format) }.join('|'), message: t("#{FORMAT_MESSAGES_SCOPE}.#{message_key}") }
  end

  def service_description_rule
    minimum_length = AuthorizationExtensions::Wallet::Service::SERVICE_DESCRIPTION_MIN_LENGTH
    letter_or_digit = AuthorizationExtensions::Wallet::Service::LETTER_OR_DIGIT.source

    { pattern: "^(?=[\\s\\S]{#{minimum_length},})[\\s\\S]*#{letter_or_digit}", flags: 'u', message: t("#{FORMAT_MESSAGES_SCOPE}.wallet_service_description.wallet_service_description_too_short") }
  end

  def purpose_rule
    minimum_length = WalletRegistry::IntendedUse::PURPOSE_MIN_LENGTH
    letter_or_digit = WalletRegistry::IntendedUse::LETTER_OR_DIGIT.source

    {
      pattern: "^(?=[\\s\\S]{#{minimum_length},})[\\s\\S]*#{letter_or_digit}", flags: 'u',
      message: t("#{INTENDED_USE_FORMAT_MESSAGES_SCOPE}.purpose.too_short"),
      too_long_message: t("#{INTENDED_USE_FORMAT_MESSAGES_SCOPE}.purpose.too_long", count: '__count__')
    }
  end

  def javascript_source(format)
    format.source.gsub('\\A', '^').gsub('\\z', '$')
  end
end
