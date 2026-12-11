class WalletRegistry::Rulebook < ApplicationRecord
  SOURCES = %w[eu_catalog national custom].freeze

  has_many :claims, -> { order(:position) }, class_name: 'WalletRegistry::RulebookClaim', inverse_of: :rulebook, dependent: :destroy

  validates :source, inclusion: { in: SOURCES }
  validates :identifier, :version, :name, presence: true
  validates :version, uniqueness: { scope: %i[source identifier] }
  validate :offers_at_least_one_format

  scope :available, -> { where(retired_at: nil) }
  scope :search, ->(query) { where('search_text LIKE ?', "%#{sanitize_sql_like(normalize_search(query))}%") if query.present? }
  scope :for_catalog, -> { available.includes(:claims).order(:name) }

  def self.normalize_search(text)
    I18n.transliterate(text.to_s, replacement: ' ').downcase.squish
  end

  def formats
    [sd_jwt_format, mdoc_format].select(&:offered?)
  end

  def format_labels
    formats.map(&:label)
  end

  def groups
    claims.group_by(&:group_name).map { |name, group_claims| { name:, claims: group_claims } }
  end

  def sd_jwt_format
    WalletRegistry::RulebookFormat.for(:sd_jwt, format_sd_jwt_vct)
  end

  def mdoc_format
    WalletRegistry::RulebookFormat.for(:mdoc, format_mdoc_doctype)
  end

  def retired?
    retired_at.present?
  end

  def refresh_search_text!
    update!(search_text: self.class.normalize_search([name, keywords, *claims.map(&:label)].join(' ')))
  end

  private

  def offers_at_least_one_format
    errors.add(:base, :without_format) if formats.empty?
  end
end
