class Setting::Group
  KEYS_BY_NAME = {
    insee_calls: %i[
      insee_calls_enabled
      insee_calls_per_minute
      insee_calls_pause_duration
      insee_skipped_identifiers
      insee_client_id
      insee_client_secret
      insee_username
      insee_password
    ],
    insee_refresh: %i[
      insee_refresh_stale_after
      insee_refresh_max_organizations_per_run
      insee_refresh_batch_size
      insee_refresh_batch_interval
    ],
    proconnect: %i[proconnect_id_token_signature_check],
    wallet_registry: %i[european_wallet_registry_open wallet_registry_notification_email],
    third_parties: %i[hubee_formulaire_qf_notification_emails brevo_api_key piste_api_name],
  }.freeze
  UNGROUPED = :other

  attr_reader :name, :entries

  def self.all
    groups = KEYS_BY_NAME.map { |name, keys| new(name, keys) }
    ungrouped_keys = Setting::DEFINITIONS.keys - KEYS_BY_NAME.values.flatten

    ungrouped_keys.any? ? groups + [new(UNGROUPED, ungrouped_keys)] : groups
  end

  def initialize(name, keys)
    @name = name
    @entries = keys.map { |key| Setting::Entry.new(key) }
  end
end
