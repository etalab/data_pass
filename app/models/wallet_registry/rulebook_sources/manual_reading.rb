class WalletRegistry::RulebookSources::ManualReading
  PATH = Rails.root.join('db/wallet_registry/releve_catalogue_ue.yml')
  READING_KEYS = %w[source provisional source_details].freeze
  OPTIONAL_RULEBOOK_KEYS = %w[category version_label documentation_url schema_uri keywords format_sd_jwt_vct format_mdoc_doctype provisional_note].freeze
  OPTIONAL_CLAIM_KEYS = %w[description sd_jwt_path mdoc_path].freeze

  class InvalidReading < StandardError; end

  def self.import!(path = PATH)
    new(path).import!
  end

  def initialize(path = PATH)
    @config = YAML.safe_load_file(path)
  end

  def import!
    WalletRegistry::Rulebook.transaction do
      rulebooks.map { |payload| WalletRegistry::ImportRulebook.call(payload) }.tap { |in_service| retire_all_but(in_service) }
    end
  end

  def rulebooks
    entries = @config.fetch('rulebooks')
    refuse_several_versions_in_service(entries.map { |entry| entry.fetch('identifier') })
    entries.map { |entry| rulebook_payload(entry) }
  end

  private

  def refuse_several_versions_in_service(identifiers)
    duplicates = identifiers.tally.select { |_, count| count > 1 }.keys
    raise InvalidReading, "Plusieurs versions en service dans le relevé : #{duplicates.join(', ')}" if duplicates.any?
  end

  def retire_all_but(in_service)
    WalletRegistry::Rulebook.available.where(source: @config.fetch('source')).where.not(id: in_service)
      .find_each { |rulebook| rulebook.update!(retired_at: Time.current) }
  end

  def rulebook_payload(entry)
    OPTIONAL_RULEBOOK_KEYS.index_with(nil)
      .merge(READING_KEYS.index_with { |key| @config.fetch(key) })
      .merge(entry.except('groups'))
      .merge('claims' => claims_payload(entry.fetch('groups')))
  end

  def claims_payload(groups)
    groups.flat_map { |group| group.fetch('claims').map { |claim| claim.merge('group_name' => group.fetch('name')) } }
      .each_with_index.map { |claim, index| OPTIONAL_CLAIM_KEYS.index_with(nil).merge(claim, 'position' => index + 1) }
  end
end
