class Organisms::WalletRegistry::FormBodyComponent < ApplicationComponent
  FORMAT_MESSAGES_SCOPE = 'activerecord.errors.models.authorization_request/registre_wallet.attributes'.freeze
  INTENDED_USE_FORMAT_MESSAGES_SCOPE = 'activerecord.errors.models.wallet_registry/intended_use.attributes'.freeze

  def initialize(authorization_request:, form:, current_step:, wizard_step:)
    @authorization_request = authorization_request
    @form = form
    @current_step = current_step
    @wizard_step = wizard_step
  end

  private

  attr_reader :authorization_request, :form, :current_step

  def wizard_step?
    @wizard_step
  end

  def body_data
    return { controller: 'field-format', field_format_messages_value: field_format_messages } unless authorization_request.persisted?

    {
      controller: 'autosave field-format',
      field_format_messages_value: field_format_messages,
      autosave_url_value: helpers.authorization_request_form_autosave_path(form_uid: authorization_request.form_uid, authorization_request_id: authorization_request.id),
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

  def field_format_messages
    {
      https_url: t("#{FORMAT_MESSAGES_SCOPE}.wallet_website_url.wallet_https_format"),
      email: t("#{FORMAT_MESSAGES_SCOPE}.wallet_support_email.wallet_email_format"),
      phone: t("#{FORMAT_MESSAGES_SCOPE}.wallet_support_phone.invalid_french_phone_format"),
      contact_phone: t("#{FORMAT_MESSAGES_SCOPE}.wallet_technical_contact_phone_number.wallet_contact_phone_format"),
      max_length: t("#{FORMAT_MESSAGES_SCOPE}.wallet_service_name.wallet_service_name_too_long", count: '__count__'),
      service_identifier: t("#{FORMAT_MESSAGES_SCOPE}.wallet_service_identifier.wallet_service_identifier_format"),
      service_description: t("#{FORMAT_MESSAGES_SCOPE}.wallet_service_description.wallet_service_description_too_short"),
      **intended_use_format_messages,
    }.to_json
  end

  def intended_use_format_messages
    {
      purpose_too_short: t("#{INTENDED_USE_FORMAT_MESSAGES_SCOPE}.purpose.too_short"),
      purpose_too_long: t("#{INTENDED_USE_FORMAT_MESSAGES_SCOPE}.purpose.too_long", count: '__count__'),
      date_not_past: t("#{INTENDED_USE_FORMAT_MESSAGES_SCOPE}.start_date.past"),
      date_after: t("#{INTENDED_USE_FORMAT_MESSAGES_SCOPE}.end_date.before_start_date"),
    }
  end
end
