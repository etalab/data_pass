class Seeds::WalletRegistryTestAccounts
  REFERENCE_ORGANIZATIONS = %i[editor clamart dinum].freeze

  COPIED_ORGANIZATIONS = {
    second_company: { source: :editor, siret: '99900003000018', denomination: 'ENTREPRISE DE RECETTE DU REGISTRE' },
    epic: { source: :clamart, siret: '99900005000016', denomination: 'ÉTABLISSEMENT PUBLIC DE RECETTE DU REGISTRE', legal_category: '4110' },
    social_security_fund: { source: :clamart, siret: '99900007000014', denomination: 'CAISSE DE RECETTE DU REGISTRE', legal_category: '8110' },
    clamart_annex: { source: :clamart, siret: '21920023599990' },
  }.freeze

  NON_DIFFUSIBLE_ORGANIZATIONS = {
    non_diffusible_without_address: '99900001000010',
    non_diffusible_with_address: '99900002000019',
  }.freeze

  SECTOR_UNKNOWN_SIRET = '99900004000017'.freeze

  ACCOUNTS = {
    'dem-dirigeant@yopmail.com' => { organization: :editor, certified: true },
    'dem-nd-sans-adresse@yopmail.com' => { organization: :non_diffusible_without_address, certified: true },
    'dem-nd-avec-adresse@yopmail.com' => { organization: :non_diffusible_with_address, certified: true },
    'dem-epic@yopmail.com' => { organization: :epic },
    'dem-caisse@yopmail.com' => { organization: :social_security_fund },
    'dem-clamart-annexe@yopmail.com' => { organization: :clamart_annex },
    'dem-secteur-inconnu@yopmail.com' => { organization: :sector_unknown },
    'dem-clamart-non-verifie@yopmail.com' => { organization: :clamart, verified: false },
    'manager-wallet@yopmail.com' => { organization: :dinum, roles: %w[dinum:registre_wallet:manager] },
  }.freeze

  PROFILES = {
    'dem-dirigeant@yopmail.com' => { given_name: 'Gaspard', family_name: 'Demandeur dirigeant', job_title: 'Dirigeant certifié de deux entreprises', phone_number: '0199000130' },
    'dem-nd-sans-adresse@yopmail.com' => { given_name: 'Ondine', family_name: 'Demandeuse non diffusible', job_title: 'Entrepreneuse individuelle, adresse non diffusée', phone_number: '0199000131' },
    'dem-nd-avec-adresse@yopmail.com' => { given_name: 'Basile', family_name: 'Demandeur non diffusible', job_title: 'Entrepreneur individuel, adresse connue', phone_number: '0199000132' },
    'dem-epic@yopmail.com' => { given_name: 'Clémence', family_name: 'Demandeuse EPIC', job_title: 'Agente d’un établissement public industriel et commercial', phone_number: '0199000133' },
    'dem-caisse@yopmail.com' => { given_name: 'Firmin', family_name: 'Demandeur caisse', job_title: 'Agent d’une caisse de sécurité sociale', phone_number: '0199000134' },
    'dem-clamart-annexe@yopmail.com' => { given_name: 'Héloïse', family_name: 'Demandeuse annexe', job_title: 'Agente d’un établissement secondaire de la commune', phone_number: '0199000135' },
    'dem-secteur-inconnu@yopmail.com' => { given_name: 'Octave', family_name: 'Demandeur secteur inconnu', job_title: 'Chargé de mission, organisation absente de Sirene', phone_number: '0199000136' },
    'dem-clamart-non-verifie@yopmail.com' => { given_name: 'Rosalie', family_name: 'Demandeuse non vérifiée', job_title: 'Chargée de mission, rattachement non vérifié', phone_number: '0199000137' },
    'manager-wallet@yopmail.com' => { given_name: 'Lucien', family_name: 'Manager wallet', job_title: 'Responsable des habilitations du registre wallet', phone_number: '0199000138' },
  }.freeze

  def initialize(context)
    @reference_organizations = context.organizations
  end

  def perform
    skip_insee_calls_for_sector_unknown

    ACCOUNTS.each { |email, account| create_account(email, **account) }

    attach_executive_to_second_company
  end

  private

  def create_account(email, organization:, certified: false, verified: true, roles: [])
    user = User.create!(email:, roles:, **PROFILES.fetch(email))
    link = user.add_to_organization(organizations.fetch(organization), current: true, **link_attributes(verified))

    link.update!(dirigeant_verified_at: Time.zone.now) if certified
  end

  def attach_executive_to_second_company
    User.find_by!(email: 'dem-dirigeant@yopmail.com').add_to_organization(organizations.fetch(:second_company), **link_attributes(true))
  end

  def skip_insee_calls_for_sector_unknown
    Setting.set(:insee_skipped_identifiers, Setting.fetch(:insee_skipped_identifiers) | [SECTOR_UNKNOWN_SIRET])
  end

  def organizations
    @organizations ||= REFERENCE_ORGANIZATIONS.index_with { |key| @reference_organizations.fetch(key) }
      .merge(COPIED_ORGANIZATIONS.transform_values { |organization| copy_organization(**organization) })
      .merge(NON_DIFFUSIBLE_ORGANIZATIONS.transform_values { |siret| create_organization(siret, insee_fixture(siret)) })
      .merge(sector_unknown: create_organization(SECTOR_UNKNOWN_SIRET, {}))
  end

  def copy_organization(source:, siret:, denomination: nil, legal_category: nil)
    payload = @reference_organizations.fetch(source).insee_payload.deep_dup
    payload['etablissement'].merge!('siret' => siret, 'siren' => siret.first(9), 'nic' => siret.last(5))
    unite_legale = payload['etablissement']['uniteLegale']
    unite_legale['denominationUniteLegale'] = denomination if denomination
    unite_legale['categorieJuridiqueUniteLegale'] = legal_category if legal_category

    create_organization(siret, payload)
  end

  def create_organization(siret, insee_payload)
    Organization.create!(legal_entity_id: siret, insee_payload:, last_insee_payload_updated_at: DateTime.now)
  end

  def insee_fixture(siret)
    JSON.parse(Rails.root.join('spec', 'fixtures', 'insee', "#{siret}.json").read)
  end

  def link_attributes(verified)
    return { verified: false } unless verified

    { verified: true, identity_federator: 'pro_connect', identity_provider_uid: IdentityProvider::PRO_CONNECT_IDENTITY_PROVIDER_UID }
  end
end
