class WalletRegistry::RulebookClaim < ApplicationRecord
  include WalletRegistry::FrozenOnceRequested

  FROZEN_SUBJECT = 'donnée'.freeze
  FROZEN_ATTRIBUTES = %w[rulebook_id identifier label requirement group_name description position sd_jwt_path mdoc_path].freeze
  REQUIREMENTS = %w[mandatory optional_by_country optional_by_issuer].freeze

  belongs_to :rulebook, class_name: 'WalletRegistry::Rulebook', inverse_of: :claims

  validates :identifier, presence: true, uniqueness: { scope: :rulebook_id }
  validates :label, :group_name, :position, presence: true
  validates :requirement, inclusion: { in: REQUIREMENTS }

  def may_be_missing?
    requirement != 'mandatory'
  end

  def requested_version?
    WalletRegistry::IntendedUseRulebook.exists?(rulebook_id: [rulebook_id, rulebook_id_in_database].compact)
  end

  private

  def rulebook_of_the_version
    rulebook
  end
end
