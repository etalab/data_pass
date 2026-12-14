class WalletRegistry::IntendedUseClaim < ApplicationRecord
  belongs_to :intended_use, class_name: 'WalletRegistry::IntendedUse', inverse_of: :requested_claims
  belongs_to :rulebook_claim, class_name: 'WalletRegistry::RulebookClaim'
end
