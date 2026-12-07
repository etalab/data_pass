class Organisms::WalletRegistry::FormBodyComponent < ApplicationComponent
  FORMAT_MESSAGES_SCOPE = 'activerecord.errors.models.authorization_request/registre_wallet.attributes'.freeze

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
    return { controller: 'field-format', field_format_messages_value: field_format_messages } unless autosave?

    {
      controller: 'autosave field-format',
      field_format_messages_value: field_format_messages,
      autosave_url_value: helpers.authorization_request_form_autosave_path(form_uid: authorization_request.form_uid, authorization_request_id: authorization_request.id),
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
    { wallet_support: form.field_id(:wallet_support_url), identity_state: 'wallet-identity-refresh', identity_address: 'wallet-identity-refresh' }
  end

  def field_format_messages
    {
      https_url: t("#{FORMAT_MESSAGES_SCOPE}.wallet_website_url.wallet_https_format"),
      email: t("#{FORMAT_MESSAGES_SCOPE}.wallet_support_email.wallet_email_format"),
      phone: t("#{FORMAT_MESSAGES_SCOPE}.wallet_support_phone.invalid_french_phone_format"),
    }.to_json
  end
end
