class Molecules::WalletRegistry::IdentityCheckFormComponent < ApplicationComponent
  def initialize(point:, check:, authorization_request:, focus: false)
    @point = point
    @check = check
    @authorization_request = authorization_request
    @focus = focus
  end

  private

  attr_reader :point, :check, :authorization_request, :focus

  def form_url
    helpers.verification_wallet_registry_request_identity_checks_path(authorization_request)
  end

  def form_namespace
    Molecules::WalletRegistry::IdentityPointComponent.dom_id(point.key)
  end

  def reason_shown?
    check.result == 'non_conforming'
  end

  def result_errors
    check.errors.full_messages_for(:result)
  end

  def result_fieldset_class
    ['fr-fieldset fr-mt-2w', result_errors.any? ? 'fr-fieldset--error' : nil].compact.join(' ')
  end

  def result_fieldset_labelledby
    ["#{form_namespace}-result-legend", result_errors.any? ? "#{form_namespace}-result-messages" : nil].compact.join(' ')
  end

  def autofocus_reason?
    focus && check.errors.include?(:reason)
  end

  def autofocus_result?(result)
    focus && !autofocus_reason? && result == (check.result || 'conforming')
  end
end
