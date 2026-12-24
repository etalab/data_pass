class User < ApplicationRecord
  self.ignored_columns += %w[current_organization_id]

  include NotificationsSettings
  include UserRoles

  ROLES = %w[reporter instructor manager developer verifier].freeze

  validates :email,
    presence: true,
    uniqueness: true,
    format: { with: URI::MailTo::EMAIL_REGEXP }

  before_save { email.downcase! }

  validates :external_id, uniqueness: true, allow_nil: true

  validates :ban_reason, presence: true, if: :banned?

  has_many :organizations_users,
    dependent: :destroy

  has_many :organizations, through: :organizations_users

  has_one :current_organization_user,
    -> { current },
    class_name: 'OrganizationsUser',
    dependent: :nullify,
    inverse_of: :user

  has_one :current_organization,
    through: :current_organization_user,
    source: :organization

  def current_organization_verified?
    current_organization_user&.verified? || false
  end

  def current_identity_provider
    return IdentityProvider.unknown if current_organization_user.blank?

    current_organization_user.identity_provider
  end

  has_many :authorization_requests_as_applicant,
    dependent: :restrict_with_exception,
    class_name: 'AuthorizationRequest',
    inverse_of: :applicant

  has_many :authorizations_as_applicant,
    dependent: :restrict_with_exception,
    class_name: 'Authorization',
    inverse_of: :applicant

  has_many :admin_events,
    inverse_of: :admin,
    dependent: :restrict_with_exception

  has_many :authorization_request_events,
    inverse_of: :user,
    dependent: :restrict_with_exception

  has_many :executive_certifications,
    class_name: 'WalletRegistry::ExecutiveCertification',
    inverse_of: :user,
    dependent: :restrict_with_exception

  scope :with_roles, -> { where("roles <> '{}'") }
  scope :banned, -> { where.not(banned_at: nil) }
  scope :not_banned, -> { where(banned_at: nil) }

  scope :with_role_matching, lambda { |role_strings|
    where(
      'EXISTS (SELECT 1 FROM unnest(roles) AS r WHERE r IN (?))',
      role_strings
    )
  }

  scope :with_any_role_on, lambda { |definition_ids|
    ids = Array(definition_ids)
    next none if ids.empty?

    patterns = AuthorizationDefinition.where(id: ids).flat_map { |ad|
      ROLES.flat_map { |role| ["#{ad.provider_slug}:#{ad.id}:#{role}", "#{ad.provider_slug}:*:#{role}"] }
    }

    with_role_matching(patterns)
  }

  scope :with_role_for_definition, lambda { |definition_id, kind|
    fd_slug = ParsedRole.resolve_provider_slug(definition_id)
    qualifying = RoleHierarchy.qualifying_roles(kind)

    with_role_matching(
      qualifying.flat_map { |role_type| ["#{fd_slug}:#{definition_id}:#{role_type}", "#{fd_slug}:*:#{role_type}"] }
    )
  }

  scope :with_role_for_provider, lambda { |provider_slug, roles|
    where(
      'EXISTS (SELECT 1 FROM unnest(roles) AS r WHERE r LIKE ANY(ARRAY[?]))',
      roles.map { |role| "#{provider_slug}:%:#{role}" }
    )
  }

  %i[instructor developer manager reporter].each do |role|
    scope :"#{role}_for", ->(type) { with_role_for_definition(type.underscore, role) }
  end

  scope :admin, lambda {
    where("'admin' = ANY(roles)")
  }

  add_instruction_boolean_settings :submit_notifications, :messages_notifications

  has_many :oauth_applications,
    class_name: 'Doorkeeper::Application',
    as: :owner,
    dependent: :destroy

  has_many :access_grants,
    class_name: 'Doorkeeper::AccessGrant',
    foreign_key: :resource_owner_id,
    inverse_of: false,
    dependent: :delete_all

  has_many :access_tokens,
    class_name: 'Doorkeeper::AccessToken',
    foreign_key: :resource_owner_id,
    inverse_of: false,
    dependent: :delete_all

  def banned?
    banned_at.present?
  end

  def full_name
    return email unless family_name.present? && given_name.present?

    formatted_given_name = given_name_without_family_name.gsub(/\b\w+/) { |word| word.downcase.capitalize }
    "#{family_name.upcase} #{formatted_given_name}"
  end

  def name_in_reading_order
    [given_name_without_family_name, family_name].compact_blank.map { |name| name.gsub(/[[:alpha:]]+/) { |word| word.downcase.capitalize } }.join(' ').presence || email
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[
      family_name
      given_name
      email
      api_role
    ]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[
      organizations
    ]
  end

  ransacker :api_role do |_parent|
    Arel.sql(api_role_ransacker_sql)
  end

  def self.api_role_ransacker_sql
    <<~SQL.squish
      COALESCE(
        (SELECT string_agg(DISTINCT def_id, ',') FROM (
          SELECT split_part(elem, ':', 2) AS def_id
          FROM unnest(users.roles) AS elem
          WHERE elem ~ '^[^:]+:[^:]+:[^:]+$' AND split_part(elem, ':', 2) <> '*'
          #{api_role_fd_expansion_sql}
        ) expanded),
        ''
      )
    SQL
  end

  def self.api_role_fd_expansion_sql
    all_definitions = AuthorizationDefinition.all.select(&:provider_slug)
    values = all_definitions.map { |ad|
      "(#{connection.quote(ad.id)}, #{connection.quote(ad.provider_slug)})"
    }.join(', ')

    return '' if values.blank?

    <<~SQL.squish
      UNION
      SELECT ad_map.def_id
      FROM unnest(users.roles) AS elem
      JOIN (VALUES #{values}) AS ad_map(def_id, provider_slug)
        ON ad_map.provider_slug = split_part(elem, ':', 1)
      WHERE split_part(elem, ':', 2) = '*'
    SQL
  end

  def current_organization=(organization)
    return if organization.nil?

    organization_user = organizations_users.find_or_initialize_by(organization:)
    organization_user.set_as_current! if organization_user.persisted?
  end

  def add_to_organization(organization, **options)
    defaults = { verified: false, identity_federator: 'unknown', current: false }
    opts = defaults.merge(options)

    organizations_users.find_or_create_by(organization:).tap do |org_user|
      updates = opts.slice(:identity_federator, :verified, :verified_reason).compact
      updates[:identity_provider_uid] = opts[:identity_provider_uid]
      org_user.update!(updates) if updates.any?
      org_user.set_as_current! if opts[:current]
    end
  end

  private

  def given_name_without_family_name
    return given_name if given_name.blank? || family_name.blank?

    trailing_family_name = /\s+#{Regexp.escape(family_name.strip)}\z/i

    given_name.strip.sub(trailing_family_name, '')
  end
end
