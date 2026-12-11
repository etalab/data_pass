class WalletRegistry::ImportRulebook
  RULEBOOK_ATTRIBUTES = %w[name category version_label documentation_url schema_uri keywords format_sd_jwt_vct format_mdoc_doctype provisional provisional_note source_details].freeze
  CLAIM_ATTRIBUTES = %w[label description requirement group_name position sd_jwt_path mdoc_path].freeze

  def self.call(payload)
    new(payload).call
  end

  def initialize(payload)
    @payload = payload.deep_stringify_keys
  end

  def call
    WalletRegistry::Rulebook.transaction do
      rulebook = WalletRegistry::Rulebook.find_or_initialize_by(@payload.slice('source', 'identifier', 'version'))
      rulebook.update!(@payload.slice(*RULEBOOK_ATTRIBUTES).merge('retired_at' => retired_at(rulebook)))
      import_claims(rulebook)
      rulebook.reload.refresh_search_text!
      rulebook
    end
  end

  private

  def retired_at(rulebook)
    rulebook.retired_at || Time.current if @payload['retired']
  end

  def import_claims(rulebook)
    @payload.fetch('claims').each do |claim_payload|
      claim = rulebook.claims.find_or_initialize_by(identifier: claim_payload.fetch('identifier'))
      claim.update!(claim_payload.slice(*CLAIM_ATTRIBUTES))
    end
  end
end
