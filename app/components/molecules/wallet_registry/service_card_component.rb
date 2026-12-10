class Molecules::WalletRegistry::ServiceCardComponent < ApplicationComponent
  MAX_LENGTH = AuthorizationExtensions::Wallet::Service::SERVICE_NAME_MAX_LENGTH

  def initialize(authorization_request:, form:)
    @authorization_request = authorization_request
    @form = form
  end

  private

  attr_reader :authorization_request, :form

  def name
    authorization_request.wallet_service_name.to_s
  end

  def name_over_max_length?
    name.length > MAX_LENGTH
  end

  def preview_initial
    name.strip.first.presence&.upcase || '?'
  end

  def preview_name
    name.presence || form.wording_for('wallet_service.preview.placeholder')
  end

  def counter(count)
    form.wording_for('wallet_service.name_counter', count:, max: MAX_LENGTH)
  end

  def stimulus_data
    {
      controller: 'wallet-service',
      wallet_service_max_length_value: MAX_LENGTH,
      wallet_service_counter_value: counter('__count__'),
      wallet_service_placeholder_value: form.wording_for('wallet_service.preview.placeholder'),
    }
  end
end
