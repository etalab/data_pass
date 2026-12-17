# DPP-211 — relire et soumettre une demande au registre wallet
#
# Chaque demande ci-dessous a ses quatre étapes remplies : elle s’ouvre sur le
# récapitulatif, depuis « Mes demandes ». Il reste à cocher les deux
# engagements, puis à soumettre.
#
# - dem-wallet-soumission@yopmail.com : agente de la Ville de Clamart
#   (organisme public).
#   - « Recette soumission — agent public » : prête. « Soumettre la demande
#     d’enregistrement » la fait passer « En cours de vérification ».
#   - « Recette soumission — déjà soumise » : en cours de vérification, en
#     lecture seule, sans bouton.
#   - « Recette soumission — identifiant pris » : même identifiant de service
#     que « agent public », encore en brouillon. Ouvrir son récapitulatif,
#     soumettre « agent public » dans un autre onglet, puis soumettre celle-ci :
#     elle est refusée et renvoie à l’étape « Le service ».
# - dem-wallet-soumission-dirigeant@yopmail.com : dirigeant certifié de MGDIS
#   (entreprise privée).
#   - « Recette soumission — dirigeant » : le bouton devient « Se reconnecter
#     et soumettre », qui repasse par ProConnect avant la soumission.
# - dem-wallet-soumission-secteur@yopmail.com : organisation de recette
#   (SIRET fictif 99900008000013) dont Sirene ne donne pas la catégorie
#   juridique.
#   - « Recette soumission — secteur inconnu » : la soumission est refusée et
#     renvoie à l’étape « L’organisation ».
# - dem-wallet-soumission-fermee@yopmail.com : agente d’une commune de
#   recette (SIRET fictif 99900009000012) dont l’établissement est fermé dans
#   Sirene, l’unité légale restant active et publique.
#   - « Recette soumission — organisation fermée » : bouton de l’agent public ;
#     la soumission est refusée et renvoie à l’étape « L’organisation ».
# - dem-wallet-sans-sirene@yopmail.com (seed DPP-207) : second établissement
#   de Clamart, le répertoire Sirene n’a pas répondu.
#   - « Recette soumission — Sirene indisponible » : le récapitulatif annonce
#     que les informations officielles n’ont pas pu être récupérées, et la
#     soumission est refusée. « Relancer la récupération », à l’étape
#     « L’organisation », les récupère : le message disparaît et la demande
#     peut être soumise.
# - dem-wallet-soumission-dirigeant-sans-sirene@yopmail.com : dirigeant
#   certifié d’une entreprise de recette (SIRET fictif 99901000000019) dont le
#   répertoire Sirene n’a pas répondu. Le SIRET étant fictif, chaque relance
#   échoue : le cas reste en place.
#   - « Recette soumission — dirigeant sans Sirene » : le
#     récapitulatif annonce que les informations officielles n’ont pas pu être
#     récupérées, et garde pourtant « Se reconnecter et soumettre » et la
#     phrase sur la reconnexion. La soumission est refusée sans passer par
#     ProConnect.
#
# Pour ces deux organisations de recette, DataPass n’appelle jamais l’INSEE :
# leur SIRET rejoint le réglage `insee_skipped_identifiers`.

DPP211_PROOF = Rails.root.join('spec/fixtures/dummy.pdf')
DPP211_SECTOR_UNKNOWN_SIRET = '99900008000013'.freeze
DPP211_CLOSED_SIRET = '99900009000012'.freeze
DPP211_EXECUTIVE_WITHOUT_SIRENE_SIRET = '99901000000019'.freeze

def dpp211_applicant(email, organization, certified: false, **profile)
  user = User.create!(email:, **profile)
  link = user.add_to_organization(
    organization,
    current: true,
    verified: true,
    identity_federator: 'pro_connect',
    identity_provider_uid: IdentityProvider::PRO_CONNECT_IDENTITY_PROVIDER_UID
  )
  link.update!(dirigeant_verified_at: Time.zone.now) if certified
  user
end

def dpp211_contact(type, given_name, family_name, phone_number)
  {
    "#{type}_given_name": given_name,
    "#{type}_family_name": family_name,
    "#{type}_email": "#{I18n.transliterate(given_name).downcase}.#{I18n.transliterate(family_name).downcase}@exemple.fr",
    "#{type}_phone_number": phone_number,
  }
end

def dpp211_complete_request(applicant, name, identifier)
  request = AuthorizationRequest::RegistreWallet.new(
    form_uid: 'registre-wallet',
    applicant:,
    organization: applicant.current_organization,
    wallet_privacy_policy_url: 'https://www.exemple.fr/confidentialite',
    wallet_support_email: 'support@exemple.fr',
    wallet_not_registered_elsewhere: true,
    wallet_service_name: name,
    wallet_service_identifier: identifier,
    wallet_service_description: 'Location de vélos en libre-service, avec vérification de la majorité.',
    current_build_step: 'wallet_contacts',
    **dpp211_contact(:wallet_application_manager, 'Camille', 'Martin', '04 72 00 00 00'),
    **dpp211_contact(:contact_technique, 'Jules', 'Lefevre', '04 72 00 00 01'),
    **dpp211_contact(:delegue_protection_donnees, 'Alex', 'Durand', '04 72 00 00 02')
  )
  dpp211_add_intended_use(request)
  request.wallet_service_name_proof.attach(io: DPP211_PROOF.open, filename: 'justificatif-nom-du-service.pdf', content_type: 'application/pdf')
  request.save!(validate: false)
  request
end

def dpp211_add_intended_use(request)
  mdl = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')
  use = request.wallet_intended_uses.build(
    name: 'Vérifier la majorité',
    purpose: 'Vérifier que la personne a plus de 18 ans avant de lui louer un vélo.',
    start_date: Date.current + 30
  )
  use.add_rulebook(mdl).claim_ids = mdl.claims.where(identifier: 'age_over_18').ids
end

def dpp211_submit(request, applicant)
  request.assign_attributes(wallet_registration_policy_accepted: true, wallet_information_certified: true)
  result = SubmitAuthorizationRequest.call(authorization_request: request, user: applicant)
  raise "DPP-211 : soumission refusée — #{request.errors.full_messages.to_sentence}" if result.failure?
end

def dpp211_recette_organization(source, siret, denomination)
  insee_payload = source.insee_payload.deep_dup
  establishment = insee_payload['etablissement']
  establishment.merge!('siret' => siret, 'siren' => siret.first(9), 'nic' => siret.last(5))
  establishment['uniteLegale']['denominationUniteLegale'] = denomination
  yield establishment
  Setting.set(:insee_skipped_identifiers, Setting.fetch(:insee_skipped_identifiers) | [siret])
  Organization.create!(legal_entity_id: siret, legal_entity_registry: 'insee_sirene', insee_payload:, last_insee_payload_updated_at: Time.zone.now)
end

def dpp211_sector_unknown_organization(source)
  dpp211_recette_organization(source, DPP211_SECTOR_UNKNOWN_SIRET, 'ASSOCIATION DE RECETTE DE LA SOUMISSION') do |establishment|
    establishment['uniteLegale']['categorieJuridiqueUniteLegale'] = nil
  end
end

def dpp211_closed_organization(source)
  dpp211_recette_organization(source, DPP211_CLOSED_SIRET, 'COMMUNE DE RECETTE FERMÉE') do |establishment|
    establishment['periodesEtablissement'].find { |period| period['dateFin'].nil? }['etatAdministratifEtablissement'] = 'F'
  end
end

clamart = Organization.find_by!(legal_entity_id: '21920023500014', legal_entity_registry: 'insee_sirene')
mgdis = Organization.find_by!(legal_entity_id: '32816124500027', legal_entity_registry: 'insee_sirene')

agent = dpp211_applicant(
  'dem-wallet-soumission@yopmail.com', clamart,
  given_name: 'Maëlle', family_name: 'Soumission', job_title: 'Chargée de mission numérique', phone_number: '0199000145'
)
dpp211_complete_request(agent, 'Recette soumission — agent public', 'recette-soumission-agent-public')
submitted = dpp211_complete_request(agent, 'Recette soumission — déjà soumise', 'recette-soumission-velos')
dpp211_submit(submitted, agent)
dpp211_complete_request(agent, 'Recette soumission — identifiant pris', 'recette-soumission-agent-public')

executive = dpp211_applicant(
  'dem-wallet-soumission-dirigeant@yopmail.com', mgdis,
  certified: true,
  given_name: 'Armand', family_name: 'Soumission dirigeant', job_title: 'Président', phone_number: '0199000146'
)
dpp211_complete_request(executive, 'Recette soumission — dirigeant', 'recette-soumission-dirigeant')

sector_unknown_applicant = dpp211_applicant(
  'dem-wallet-soumission-secteur@yopmail.com', dpp211_sector_unknown_organization(clamart),
  given_name: 'Inès', family_name: 'Soumission secteur inconnu', job_title: 'Chargée de mission', phone_number: '0199000147'
)
dpp211_complete_request(sector_unknown_applicant, 'Recette soumission — secteur inconnu', 'recette-soumission-secteur-inconnu')

closed_organization_applicant = dpp211_applicant(
  'dem-wallet-soumission-fermee@yopmail.com', dpp211_closed_organization(clamart),
  given_name: 'Rose', family_name: 'Soumission organisation fermée', job_title: 'Chargée de mission', phone_number: '0199000148'
)
dpp211_complete_request(closed_organization_applicant, 'Recette soumission — organisation fermée', 'recette-soumission-organisation-fermee')

sirene_unavailable_applicant = User.find_by!(email: 'dem-wallet-sans-sirene@yopmail.com')
dpp211_complete_request(sirene_unavailable_applicant, 'Recette soumission — Sirene indisponible', 'recette-soumission-sirene-indisponible')

executive_without_sirene = dpp211_applicant(
  'dem-wallet-soumission-dirigeant-sans-sirene@yopmail.com',
  Organization.create!(
    legal_entity_id: DPP211_EXECUTIVE_WITHOUT_SIRENE_SIRET,
    legal_entity_registry: 'insee_sirene',
    last_insee_payload_updated_at: Time.zone.now,
    insee_consecutive_failures: 1
  ),
  certified: true,
  given_name: 'Lucien', family_name: 'Soumission dirigeant sans Sirene', job_title: 'Gérant', phone_number: '0199000149'
)
dpp211_complete_request(executive_without_sirene, 'Recette soumission — dirigeant sans Sirene', 'recette-soumission-dirigeant-sans-sirene')
