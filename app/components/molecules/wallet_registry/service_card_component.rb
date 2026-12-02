class Molecules::WalletRegistry::ServiceCardComponent < ApplicationComponent
  MAX_LENGTH = AuthorizationExtensions::WalletService::SERVICE_NAME_MAX_LENGTH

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

  def sirene_kind
    @sirene_kind ||= sirene_names.kind_of(name)
  end

  def sirene_match_message
    form.wording_for("wallet_service_name_proof.sirene_match.#{sirene_kind}") if sirene_kind
  end

  def name_proof_required?
    authorization_request.wallet_service_name_proof_required?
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
      wallet_service_sirene_names_value: sirene_names.normalized_by_kind.to_json,
      wallet_service_sirene_messages_value: IdentitySources::SireneNames::KINDS.index_with { |kind| form.wording_for("wallet_service_name_proof.sirene_match.#{kind}") }.to_json,
    }
  end

  def sirene_names
    @sirene_names ||= IdentitySources::SireneNames.new(authorization_request.organization)
  end
end
