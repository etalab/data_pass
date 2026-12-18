class AuthorizationDefinition < StaticApplicationRecord
  FEATURES_DEFAULTS = {
    messaging: true,
    message_templates: true,
    reopening: true,
    transfer: true,
    instructor_drafts: false,
    autosave: false,
    return_to_introduction_after_archive: false,
    submit_errors_in_own_summary: false,
  }.freeze

  CONFIGURATION_ATTRIBUTES = %i[
    name description link cgu_link access_link support_email public kind
    startable_by_applicant unique feature_flag
  ].freeze

  attr_accessor :id,
    :name,
    :description,
    :link,
    :access_link,
    :cgu_link,
    :support_email,
    :kind,
    :scopes,
    :blocks,
    :features,
    :stage,
    :provider_slug,
    :feature_flag

  attr_writer :startable_by_applicant,
    :public,
    :unique

  def self.backend
    yaml_records + db_records
  end

  def self.yaml_records
    AuthorizationDefinitionConfigurations.instance.all.map { |uid, hash| build(uid, hash) }
  end

  def self.db_records
    return [] unless HabilitationType.table_exists?

    HabilitationType.includes(:data_provider).map { |record| build_from_db_record(record) }
  rescue ActiveRecord::NoDatabaseError, ActiveRecord::StatementInvalid
    []
  end

  def self.build_from_db_record(record)
    build(record.uid, record.attributes.symbolize_keys.merge(
      public: record.public,
      unique: record.unique,
      startable_by_applicant: record.startable_by_applicant,
      provider: record.data_provider&.slug,
      scopes: record.scopes&.map(&:symbolize_keys),
      blocks: normalize_blocks(record.blocks),
    ))
  end

  def self.normalize_blocks(blocks)
    (blocks || []).compact_blank.map { |b| b.is_a?(Hash) ? b.symbolize_keys : { name: b } }
  end

  private_class_method :db_records, :build_from_db_record, :normalize_blocks

  def editors
    available_forms.select { |form|
      form.service_provider.present? && form.service_provider.editor?
    }.map(&:service_provider).uniq(&:id).sort_by(&:name)
  end

  def self.build(uid, hash)
    new(
      hash.slice(*CONFIGURATION_ATTRIBUTES).merge(
        id: uid.to_s,
        provider_slug: hash[:provider],
        stage: Stage.new(hash[:stage]),
        scopes: (hash[:scopes] || []).flatten.map { |scope_data| AuthorizationDefinition::Scope.new(scope_data) },
        blocks: hash[:blocks] || [],
        features: Hash(hash[:features]).transform_keys(&:to_sym),
      )
    )
  end

  def name_with_stage
    if stage.exists?
      "#{name} (#{stage.name})"
    else
      name
    end
  end

  def search_text
    I18n.transliterate([name_with_stage, provider&.name].compact_blank.join(' ')).downcase
  end

  def feature?(name)
    features.fetch(name.to_sym, FEATURES_DEFAULTS.fetch(name.to_sym))
  end

  def instructor_drafts_enabled?
    feature?(:instructor_drafts)
  end

  EXTRA_STEPS = %i[intro before_submit_summary].freeze

  def blocks_count_with_intro_and_summary
    blocks.size + EXTRA_STEPS.size
  end

  def need_homologation?
    %w[api_entreprise api_particulier].include?(id)
  end

  def france_connect?
    id == 'france_connect'
  end

  def automated_emails
    AutomatedEmails.new(self).all
  end

  def automated_emails_count
    AutomatedEmails.new(self).count
  end

  def instructors
    User.instructor_for(id)
  end

  def managers
    User.manager_for(id)
  end

  def reporters
    User.reporter_for(id)
  end

  def verifiers
    return User.none unless wallet_registry?

    User.with_role_matching([UserRoles::WALLET_REGISTRY_VERIFIER_ROLE])
  end

  def instructors_and_managers
    (instructors + managers).uniq
  end

  def instructors_or_reporters
    (instructors + reporters).uniq
  end

  def public_available_forms
    available_forms.select do |form|
      form.public &&
        form.startable_by_applicant
    end
  end

  def default_form
    available_forms.find(&:default) ||
      available_forms.first
  end

  def available_forms
    AuthorizationRequestForm
      .where(authorization_request_class:)
      .partition { |form| !form.default }
      .flatten
  end

  def public
    value_or_default(@public, true)
  end

  def unique
    value_or_default(@unique, false)
  end

  def startable_by_applicant
    value_or_default(@startable_by_applicant, true) &&
      feature_flag_enabled?
  end

  def wallet_registry?
    id == 'registre_wallet'
  end

  def transferable?
    !wallet_registry?
  end

  def feature_flag_enabled?
    return true if feature_flag.blank?

    FeatureFlag::RULES.key?(feature_flag.to_sym) && FeatureFlag.enabled?(feature_flag)
  end

  def multi_stage?
    stage.exists?
  end

  delegate :next_stage_form, :next_stage_definition, :next_stage?, :previous_stage, :previous_stage?, to: :stage

  def authorization_request_class
    @authorization_request_class ||= AuthorizationRequest.const_get(id.classify)
  end

  def authorization_request_type
    authorization_request_class_as_string.underscore.split('/').last
  end

  def authorization_request_class_as_string
    authorization_request_class.to_s
  end

  def active_authorization_requests_for(organization)
    organization
      .active_authorization_requests
      .where(type: authorization_request_class_as_string)
  end

  def provider
    DataProvider.friendly.find(@provider_slug)
  rescue ActiveRecord::RecordNotFound
    nil
  end
end
