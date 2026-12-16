class WalletRegistry::ImportRulebook
  def self.call(payload)
    new(payload).call
  end

  def initialize(payload)
    @payload = payload.deep_stringify_keys
  end

  def call
    WalletRegistry::Rulebook.transaction do
      rulebook = WalletRegistry::Rulebook.find_or_initialize_by(@payload.slice('source', 'identifier', 'version'))
      rulebook.update!(@payload.except('claims').merge('retired_at' => nil))
      import_claims(rulebook)
      rulebook
    end
  end

  private

  def import_claims(rulebook)
    rulebook.claims.where.not(identifier: @payload.fetch('claims').pluck('identifier')).destroy_all
    @payload.fetch('claims').each do |claim_payload|
      claim = rulebook.claims.find_or_initialize_by(identifier: claim_payload.fetch('identifier'))
      claim.update!(claim_payload)
    end
  end
end
