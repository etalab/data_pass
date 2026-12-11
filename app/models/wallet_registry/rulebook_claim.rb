class WalletRegistry::RulebookClaim < ApplicationRecord
  REQUIREMENTS = %w[mandatory optional_by_country optional_by_issuer].freeze

  belongs_to :rulebook, class_name: 'WalletRegistry::Rulebook', inverse_of: :claims

  validates :identifier, presence: true, uniqueness: { scope: :rulebook_id }
  validates :label, :group_name, :position, presence: true
  validates :requirement, inclusion: { in: REQUIREMENTS }

  def may_be_missing?
    requirement != 'mandatory'
  end

  def path_for(rulebook_format)
    rulebook_format.path_of(self)
  end

  def format_count
    [sd_jwt_path, mdoc_path].count(&:present?)
  end
end
