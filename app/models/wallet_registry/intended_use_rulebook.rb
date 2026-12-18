class WalletRegistry::IntendedUseRulebook < ApplicationRecord
  belongs_to :intended_use, class_name: 'WalletRegistry::IntendedUse', inverse_of: :requested_rulebooks
  belongs_to :rulebook, class_name: 'WalletRegistry::Rulebook'
  has_many :requested_claims, class_name: 'WalletRegistry::IntendedUseClaim', inverse_of: :intended_use_rulebook, dependent: :destroy, autosave: true

  delegate :name, :groups, :formats, :format_labels, :category, :version_label, :documentation_url, :provisional_note, to: :rulebook

  def display_name
    name
  end

  def missing_claims_error
    errors.delete(:requested_claims, :blank)
    errors.add(:requested_claims, :blank) if claim_count.zero?
  end

  def claim_ids
    active_requested_claims.map(&:rulebook_claim_id)
  end

  def claim_ids=(ids)
    wanted = claim_ids_of_this_rulebook(ids)

    requested_claims.each { |claim| claim.mark_for_destruction unless wanted.include?(claim.rulebook_claim_id) }
    (wanted - claim_ids).each { |rulebook_claim_id| requested_claims.build(rulebook_claim_id:) }
  end

  def claims
    ids = claim_ids
    rulebook.claims.select { |claim| ids.include?(claim.id) }
  end

  def checked_count(claims)
    ids = claim_ids
    claims.count { |claim| ids.include?(claim.id) }
  end

  def claim_count
    claim_ids.size
  end

  def credentials
    return formats.filter_map { |format| format.credential_for(claims) } unless formats_copied?

    copied_formats.filter_map { |format| format.credential_for(copied_claims) }
  end

  def copy_formats
    assign_attributes(sd_jwt_vct: rulebook.format_sd_jwt_vct, mdoc_doctype: rulebook.format_mdoc_doctype, formats_copied_at: Time.current)
    active_requested_claims.each(&:copy_paths)
  end

  private

  def formats_copied?
    formats_copied_at.present?
  end

  def copied_formats
    WalletRegistry::RulebookFormat.offered(sd_jwt_vct:, mdoc_doctype:)
  end

  def copied_claims
    catalog_order = rulebook.claims.map(&:id)

    active_requested_claims.sort_by { |claim| catalog_order.index(claim.rulebook_claim_id) || catalog_order.size }
  end

  def active_requested_claims
    requested_claims.reject(&:marked_for_destruction?)
  end

  def claim_ids_of_this_rulebook(ids)
    WalletRegistry::RulebookClaim.where(rulebook_id:, id: Array(ids).compact_blank).ids
  end
end
