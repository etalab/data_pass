class Atoms::WalletRegistry::StepActionButtonComponent < ApplicationComponent
  def initialize(authorization_request:, command:, label:, **html_options)
    @authorization_request = authorization_request
    @command = command
    @label = label
    @html_options = html_options
  end

  def call
    button_tag(label, type: 'submit', name: 'wallet_command', value: command, formaction: action_url, formnovalidate: true, **html_options)
  end

  private

  attr_reader :authorization_request, :command, :label, :html_options

  def action_url
    authorization_request_form_wallet_intended_uses_path(form_uid: authorization_request.form_uid, authorization_request_id: authorization_request.id)
  end
end
