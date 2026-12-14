class WalletRegistry::IntendedUseRulebook < ApplicationRecord
  belongs_to :intended_use, class_name: 'WalletRegistry::IntendedUse', inverse_of: :requested_rulebooks
  belongs_to :rulebook, class_name: 'WalletRegistry::Rulebook'

  delegate :name, :groups, :formats, :format_labels, :category, :version_label, :documentation_url, :provisional_note, to: :rulebook

  def selected_claim_ids
    requested_claims.map(&:rulebook_claim_id)
  end

  def selected_claim_ids=(ids)
    wanted = rulebook_claim_ids & Array(ids).compact_blank.map(&:to_i)

    requested_claims.each { |claim| claim.mark_for_destruction unless wanted.include?(claim.rulebook_claim_id) }
    (wanted - selected_claim_ids).each { |rulebook_claim_id| intended_use.requested_claims.build(rulebook_claim_id:) }
  end

  def withdraw
    requested_claims.each(&:mark_for_destruction)
    mark_for_destruction
  end

  def selected_claims
    ids = selected_claim_ids
    rulebook.claims.select { |claim| ids.include?(claim.id) }
  end

  def claim_count
    selected_claim_ids.size
  end

  def credentials
    claims = selected_claims
    formats.map { |format| format.credential_for(claims) }
  end

  private

  def requested_claims
    ids = rulebook_claim_ids
    intended_use.active_requested_claims.select { |claim| ids.include?(claim.rulebook_claim_id) }
  end

  def rulebook_claim_ids
    @rulebook_claim_ids ||= WalletRegistry::RulebookClaim.where(rulebook_id:).ids
  end
end
