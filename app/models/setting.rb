class Setting < ApplicationRecord
  class UnknownKeyError < StandardError; end

  DEFINITIONS = {
    insee_client_id: { type: :string, env: 'INSEE_CLIENT_ID', credential: %i[insee_client_id], secret: true },
    insee_client_secret: { type: :string, env: 'INSEE_CLIENT_SECRET', credential: %i[insee_client_secret], secret: true },
    insee_username: { type: :string, env: 'INSEE_USERNAME', credential: %i[insee_username], secret: true },
    insee_password: { type: :string, env: 'INSEE_PASSWORD', credential: %i[insee_password], secret: true },
    insee_calls_enabled: { type: :enabled_unless_false, env: 'INSEE_CALLS_ENABLED', default: true },
    insee_calls_pause_duration: { type: :duration, default: 1.hour },
    hubee_formulaire_qf_notification_emails: {
      type: :list,
      env: 'HUBEE_FORMULAIRE_QF_NOTIFICATION_EMAILS',
      credential: %i[hubee_formulaire_qf_notification_emails],
      secret: false,
      format: :email,
      default: [],
    },
    insee_calls_per_minute: { type: :integer, default: 250 },
    insee_refresh_batch_size: { type: :integer, default: 200 },
    insee_refresh_batch_interval: { type: :duration, default: 1.minute },
    insee_refresh_max_organizations_per_run: { type: :integer, default: 11_000 },
    insee_refresh_stale_after: { type: :duration, default: 30.days },
    insee_skipped_identifiers: { type: :list, default: [] },
    piste_api_name: { type: :string, env: 'PISTE_API_NAME', default: 'CaptchEtat v2' },
    proconnect_id_token_signature_check: {
      type: :enabled_unless_false,
      env: 'PROCONNECT_ID_TOKEN_SIGNATURE_CHECK',
      default: true,
      console_only: true,
    },
    european_wallet_registry_open: { type: :enabled_if_true, env: 'EUROPEAN_WALLET_REGISTRY_OPEN', default: false },
    wallet_registry_notification_email: {
      type: :string,
      env: 'WALLET_REGISTRY_NOTIFICATION_EMAIL',
      format: :email,
      default: 'datapass@api.gouv.fr',
    },
    brevo_api_key: { type: :string, env: 'BREVO_API_KEY', credential: %i[brevo_api_key], secret: true },
  }.freeze

  LIST_SEPARATOR = /[,;\n]/

  StoredValues = Data.define(:values, :version)

  encrypts :value, deterministic: false

  validates :key, presence: true, uniqueness: true, inclusion: { in: DEFINITIONS.keys.map(&:to_s) }

  delegate :displayed_value, :source, to: :entry

  def entry
    Entry.new(key)
  end

  class << self
    def fetch(key)
      definition = definition_for(key)
      raw = raw_value_for(key, definition)

      return definition[:default] if raw.nil?

      cast(raw, definition[:type])
    end

    def set(key, value)
      definition_for(key)

      find_or_initialize_by(key: key.to_s).update!(value: serialized_value(value))
      value
    end

    def unset(key)
      definition_for(key)

      find_by(key: key.to_s)&.update!(value: nil)
    end

    def overridden_keys
      stored_values.compact_blank.keys
    end

    def source_of(key)
      definition = definition_for(key)

      return :database if stored_values[key.to_s].present?
      return :environment if environment_value(definition)
      return :credential if credential_value(definition).present?

      :default
    end

    def raw_value_of(key)
      raw_value_for(key, definition_for(key))
    end

    def definition_for(key)
      DEFINITIONS.fetch(key.to_sym) { raise UnknownKeyError, "Unknown setting '#{key}'" }
    end

    def invalidate_cache!
      @stored_values = nil
    end

    private

    def raw_value_for(key, definition)
      stored_values[key.to_s].presence ||
        environment_value(definition) ||
        credential_value(definition)
    end

    def environment_value(definition)
      return if definition[:env].nil?

      ENV[definition[:env]].presence
    end

    def credential_value(definition)
      return if definition[:credential].nil?

      Rails.application.credentials.dig(*definition[:credential])
    end

    def serialized_value(value)
      value.is_a?(Array) ? value.join(',') : value.to_s
    end

    def cast(value, type)
      case type
      when :integer then Integer(value)
      when :duration then Integer(value).seconds
      when :enabled_unless_false then value.to_s != 'false'
      when :enabled_if_true then value.to_s == 'true'
      when :list then cast_list(value)
      else value
      end
    end

    def cast_list(value)
      Array(value).flat_map { |entry| entry.to_s.split(LIST_SEPARATOR) }.map { |item| item.gsub(/\s/, '') }.compact_blank
    end

    def stored_values
      current_stored_values.values
    rescue ActiveRecord::NoDatabaseError
      {}
    rescue ActiveRecord::StatementInvalid => e
      raise unless e.cause.is_a?(PG::UndefinedTable)

      {}
    end

    def readable_stored_values
      all.to_a.filter_map { |setting| readable_entry(setting) }.to_h
    end

    def readable_entry(setting)
      [setting.key, setting.value]
    rescue ActiveRecord::Encryption::Errors::Base => e
      Sentry.capture_exception(e, level: :warning)

      nil
    end

    def current_stored_values
      current_version = table_version
      cached = @stored_values
      return cached if cached&.version == current_version

      @stored_values = StoredValues.new(values: readable_stored_values, version: current_version)
    end

    def table_version
      unscoped.pick(Arel.sql('COUNT(*)'), Arel.sql('MAX(updated_at)'))
    end
  end
end
