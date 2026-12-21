class WalletRegistry::Rulebook < ApplicationRecord
  include WalletRegistry::FrozenOnceRequested

  SOURCES = %w[eu_catalog national custom].freeze
  FROZEN_SUBJECT = 'version'.freeze
  FROZEN_ATTRIBUTES = %w[source identifier version name category version_label schema_uri format_sd_jwt_vct format_mdoc_doctype].freeze
  SEARCH_CONDITION = <<~SQL.squish.freeze
    unaccent(concat_ws(' ', wallet_registry_rulebooks.name, wallet_registry_rulebooks.keywords)) ILIKE unaccent(:pattern)
    OR EXISTS (
      SELECT 1 FROM wallet_registry_rulebook_claims
      WHERE wallet_registry_rulebook_claims.rulebook_id = wallet_registry_rulebooks.id
      AND unaccent(wallet_registry_rulebook_claims.label) ILIKE unaccent(:pattern)
    )
  SQL

  has_many :claims, -> { order(:position) }, class_name: 'WalletRegistry::RulebookClaim', inverse_of: :rulebook, dependent: :destroy

  validates :source, inclusion: { in: SOURCES }
  validates :identifier, :version, :name, presence: true
  validates :version, uniqueness: { scope: %i[source identifier] }
  validate :offers_at_least_one_format

  scope :available, -> { where(retired_at: nil) }
  scope :search, ->(query) { where(SEARCH_CONDITION, pattern: "%#{sanitize_sql_like(query.squish)}%") if query.present? }
  scope :for_catalog, -> { available.includes(:claims).order(:name) }

  def formats
    [
      (WalletRegistry::RulebookFormat::SdJwt.new(format_sd_jwt_vct) if format_sd_jwt_vct.present?),
      (WalletRegistry::RulebookFormat::Mdoc.new(format_mdoc_doctype) if format_mdoc_doctype.present?)
    ].compact
  end

  def format_labels
    formats.map(&:label)
  end

  def groups
    claims.group_by(&:group_name).map { |name, group_claims| { name:, claims: group_claims } }
  end

  def requested_version?
    persisted? && WalletRegistry::IntendedUseRulebook.exists?(rulebook_id: id)
  end

  private

  def rulebook_of_the_version
    self
  end

  def offers_at_least_one_format
    errors.add(:base, :without_format) if formats.empty?
  end
end
