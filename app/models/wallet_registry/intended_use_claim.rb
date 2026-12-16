class WalletRegistry::IntendedUseClaim < ApplicationRecord
  belongs_to :intended_use_rulebook, class_name: 'WalletRegistry::IntendedUseRulebook', inverse_of: :requested_claims
  belongs_to :rulebook_claim, class_name: 'WalletRegistry::RulebookClaim'

  validate :claim_of_the_requested_rulebook

  def copy_paths
    assign_attributes(sd_jwt_path: rulebook_claim.sd_jwt_path, mdoc_path: rulebook_claim.mdoc_path)
  end

  private

  def claim_of_the_requested_rulebook
    return if rulebook_claim.nil? || intended_use_rulebook.nil?

    errors.add(:rulebook_claim, :other_rulebook) unless rulebook_claim.rulebook_id == intended_use_rulebook.rulebook_id
  end
end
