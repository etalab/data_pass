class WalletRegistry::ImportRulebook
  class RequestedClaimRemoved < StandardError; end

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
    removed_claims = rulebook.claims.where.not(identifier: @payload.fetch('claims').pluck('identifier'))
    refuse_removal_of_requested_claims(rulebook, removed_claims)
    removed_claims.destroy_all
    @payload.fetch('claims').each do |claim_payload|
      claim = rulebook.claims.find_or_initialize_by(identifier: claim_payload.fetch('identifier'))
      claim.update!(claim_payload)
    end
  end

  def refuse_removal_of_requested_claims(rulebook, removed_claims)
    requested = removed_claims.where(id: WalletRegistry::IntendedUseClaim.select(:rulebook_claim_id)).pluck(:identifier)
    return if requested.empty?

    raise RequestedClaimRemoved, "#{rulebook.identifier} v#{rulebook.version} : #{requested.join(', ')} sont demandées par des utilisations prévues. Publiez une nouvelle version au lieu de les retirer."
  end
end
