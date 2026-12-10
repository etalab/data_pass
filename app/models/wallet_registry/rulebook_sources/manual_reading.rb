class WalletRegistry::RulebookSources::ManualReading
  PATH = Rails.root.join('db/wallet_registry/releve_catalogue_ue.yml')
  RULEBOOK_KEYS = %w[identifier version retired name category version_label documentation_url schema_uri keywords provisional_note].freeze

  class InvalidReading < StandardError; end

  def self.import!(path = PATH)
    new(path).rulebooks.map { |payload| WalletRegistry::ImportRulebook.call(payload) }
  end

  def initialize(path = PATH)
    @config = YAML.safe_load_file(path)
  end

  def rulebooks
    entries = @config.fetch('rulebooks')
    refuse_duplicates(entries.map { |entry| entry.values_at('identifier', 'version').join(' ') }, 'Versions en double dans le relevé')
    refuse_duplicates(entries.reject { |entry| entry['retired'] }.map { |entry| entry.fetch('identifier') }, 'Plusieurs versions en service dans le relevé')
    entries.map { |entry| rulebook_payload(entry) }
  end

  private

  def refuse_duplicates(keys, message)
    duplicates = keys.tally.select { |_, count| count > 1 }.keys
    raise InvalidReading, "#{message} : #{duplicates.join(', ')}" if duplicates.any?
  end

  def rulebook_payload(hash)
    hash.slice(*RULEBOOK_KEYS).merge(
      'source' => @config.fetch('source'),
      'provisional' => @config.fetch('provisional'),
      'source_details' => @config.fetch('source_details'),
      'claims' => claims_payload(hash.fetch('groups'))
    ).merge(formats_payload(hash.fetch('formats')))
  end

  def formats_payload(formats)
    unknown_formats = formats.keys - WalletRegistry::RulebookFormat::LABELS.keys
    raise InvalidReading, "Formats inconnus dans le relevé : #{unknown_formats.join(', ')}" if unknown_formats.any?

    {
      'format_sd_jwt_vct' => Array(formats.dig(WalletRegistry::RulebookFormat::SD_JWT, 'vct_values')).first,
      'format_mdoc_doctype' => formats.dig(WalletRegistry::RulebookFormat::MDOC, 'doctype_value')
    }
  end

  def claims_payload(groups)
    groups.flat_map { |group| group.fetch('claims').map { |claim| claim.merge('group_name' => group.fetch('name')) } }
      .each_with_index.map { |claim, index| claim_payload(claim, index + 1) }
  end

  def claim_payload(claim, position)
    {
      'identifier' => claim.fetch('id'),
      'label' => claim.fetch('label'),
      'description' => claim['description'],
      'requirement' => claim.fetch('presence'),
      'group_name' => claim.fetch('group_name'),
      'position' => position,
      'sd_jwt_path' => claim.fetch('paths')[WalletRegistry::RulebookFormat::SD_JWT],
      'mdoc_path' => claim.fetch('paths')[WalletRegistry::RulebookFormat::MDOC]
    }
  end
end
