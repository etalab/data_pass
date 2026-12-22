class Organization < ApplicationRecord
  self.ignored_columns += %w[siret]

  LEGAL_CATEGORY_MAP = {
    '7210' => :commune,
    '7220' => :dept,
    '7230' => :region,
  }.freeze
  private_constant :LEGAL_CATEGORY_MAP

  INSEE_REFRESH_COOLDOWN = 24.hours
  INSEE_WITHHELD_VALUE = '[ND]'.freeze

  validates :legal_entity_id, presence: true, uniqueness: { scope: :legal_entity_registry }
  validates :legal_entity_id, siret: true, if: -> { legal_entity_registry == 'insee_sirene' }

  has_many :organizations_users,
    dependent: :destroy
  has_many :users, through: :organizations_users

  has_many :authorization_requests,
    dependent: :restrict_with_exception

  has_many :executive_certifications,
    class_name: 'WalletRegistry::ExecutiveCertification',
    inverse_of: :organization,
    dependent: :restrict_with_exception

  has_many :authorizations,
    through: :authorization_requests

  has_many :active_authorization_requests,
    -> { active },
    dependent: :restrict_with_exception,
    class_name: 'AuthorizationRequest',
    inverse_of: :organization

  has_many :instructor_draft_requests,
    dependent: :destroy,
    inverse_of: :organization

  scope :registered_in_insee_sirene, -> { where(legal_entity_registry: 'insee_sirene') }
  scope :without_insee_payload, lambda {
    registered_in_insee_sirene.where(insee_payload: nil)
      .or(registered_in_insee_sirene.where(Arel.sql("insee_payload = '{}'::jsonb")))
  }
  scope :never_insee_refreshed, -> { registered_in_insee_sirene.where(last_insee_payload_updated_at: nil) }
  scope :with_stale_insee_payload, lambda {
    registered_in_insee_sirene.where(last_insee_payload_updated_at: ..Setting.fetch(:insee_refresh_stale_after).ago)
  }
  scope :with_fresh_insee_payload, lambda {
    registered_in_insee_sirene.where(arel_table[:last_insee_payload_updated_at].gt(Setting.fetch(:insee_refresh_stale_after).ago))
  }
  scope :with_insee_failures, -> { registered_in_insee_sirene.where(insee_consecutive_failures: 1..) }
  scope :insee_skipped, lambda {
    identifiers = Setting.fetch(:insee_skipped_identifiers)

    registered_in_insee_sirene.where(legal_entity_id: identifiers)
      .or(registered_in_insee_sirene.where('left(legal_entity_id, 9) IN (?)', identifiers))
  }
  scope :needing_insee_refresh, lambda {
    never_insee_refreshed.or(with_stale_insee_payload)
      .where.not(id: insee_skipped.select(:id))
      .order(:insee_consecutive_failures)
      .order(Arel.sql('last_insee_payload_updated_at ASC NULLS FIRST'))
  }

  def siret
    return if foreign?

    legal_entity_id
  end

  def name
    return "L'organisation #{legal_entity_id} (issu de #{legal_entity_registry})" if foreign?
    return "#{nom} #{prenom}".strip if personne_physique?

    denomination || "l'organisation #{legal_entity_id} (nom inconnu)"
  end

  def name_withheld?
    name.include?(INSEE_WITHHELD_VALUE)
  end

  def denomination
    unite_legale['denominationUniteLegale']
  end

  def personne_physique?
    unite_legale['categorieJuridiqueUniteLegale'] == '1000'
  end

  def legal_category
    LEGAL_CATEGORY_MAP.fetch(unite_legale['categorieJuridiqueUniteLegale'], :other)
  end

  def legal_category_code
    unite_legale['categorieJuridiqueUniteLegale']
  end

  def etablissement_diffusible?
    diffusion_status = insee_payload.dig('etablissement', 'statutDiffusionEtablissement')

    diffusion_status.blank? || diffusion_status == 'O'
  end

  def insee_payload
    self[:insee_payload] || {}
  end

  def unite_legale
    insee_payload.dig('etablissement', 'uniteLegale') || {}
  end

  def code_commune_etablissement
    insee_payload.dig('etablissement', 'adresseEtablissement', 'codeCommuneEtablissement')
  end

  def last_insee_update_within_24h?
    return false if last_insee_payload_updated_at.blank?

    last_insee_payload_updated_at > INSEE_REFRESH_COOLDOWN.ago
  end

  def insee_refresh_due?
    !foreign? && !last_insee_update_within_24h? && !insee_skipped?
  end

  def insee_skipped?
    return false if foreign?

    identifiers = Setting.fetch(:insee_skipped_identifiers)

    identifiers.include?(legal_entity_id) || identifiers.include?(legal_entity_id.first(9))
  end

  def foreign?
    legal_entity_registry != 'insee_sirene'
  end

  def closed?
    return false if insee_payload.blank?

    insee_latest_etablissement_period['etatAdministratifEtablissement'] == 'F'
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[
      legal_entity_id
      name
    ]
  end

  def self.ransackable_associations(_auth_object = nil)
    []
  end

  ransacker :name do |parent|
    payload_node = parent.table[:insee_payload]

    etablissement_node = Arel::Nodes::InfixOperation.new('->', payload_node, Arel::Nodes.build_quoted('etablissement'))
    unite_legale_node = Arel::Nodes::InfixOperation.new('->', etablissement_node, Arel::Nodes.build_quoted('uniteLegale'))

    Arel::Nodes::InfixOperation.new('->>', unite_legale_node, Arel::Nodes.build_quoted('denominationUniteLegale'))
  end

  def valid_authorizations_of(klass)
    authorizations.validated.where(authorization_request_class: klass.to_s)
  end

  private

  def nom
    unite_legale['nomUniteLegale'].to_s
  end

  def prenom
    unite_legale['prenom1UniteLegale'].to_s
  end

  def insee_latest_etablissement_period
    return unless insee_payload['etablissement']

    insee_payload['etablissement']['periodesEtablissement'].find do |period|
      period['dateFin'].nil?
    end
  end
end
