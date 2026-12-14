# DPP-207 — étape « L’organisation » du registre wallet
#
# Un brouillon par compte, à rouvrir depuis « Mes demandes ». L’identité de
# l’organisation est lue en direct dans ses données INSEE tant que la demande
# est un brouillon : c’est l’état de l’organisation qui fait chaque cas.
#
# - dem-wallet-clamart@yopmail.com : Ville de Clamart, organisme public,
#   brouillon prérempli (politique de confidentialité, adresse électronique
#   nominative, téléphone).
# - dem-wallet-chargement@yopmail.com : Ville de Paris, données INSEE pas
#   encore arrivées. Le bouton de mise à jour les récupère auprès de l’INSEE.
# - dem-wallet-sans-sirene@yopmail.com : Clamart, second établissement, le
#   répertoire Sirene n’a pas répondu. « Relancer la récupération » les
#   récupère auprès de l’INSEE.
# - dem-wallet-dirigeant-a-verifier@yopmail.com : entreprise privée, sans
#   certification de dirigeant.
#
# Les deux organisations sans données restent dans leur état 24 h : passé ce
# délai, la première page ouverte relance la lecture INSEE et le cas disparaît.
#
# Cas sans brouillon, avec les comptes du registre (`wallet_registry_test_accounts.rb`) :
# dem-dirigeant (dirigeant certifié), dem-nd-avec-adresse et dem-nd-sans-adresse
# (établissements non diffusibles).

def dpp207_applicant(email, organization, **profile)
  user = User.create!(email:, **profile)
  user.add_to_organization(
    organization,
    current: true,
    verified: true,
    identity_federator: 'pro_connect',
    identity_provider_uid: IdentityProvider::PRO_CONNECT_IDENTITY_PROVIDER_UID
  )
  user
end

def dpp207_draft(applicant, **attributes)
  AuthorizationRequest::RegistreWallet.create!(
    form_uid: 'registre-wallet',
    applicant:,
    organization: applicant.current_organization,
    **attributes
  )
end

def dpp207_organization_without_insee_data(siret, insee_consecutive_failures:)
  Organization.create!(
    legal_entity_id: siret,
    legal_entity_registry: 'insee_sirene',
    last_insee_payload_updated_at: Time.zone.now,
    insee_consecutive_failures:
  )
end

clamart = Organization.find_by!(legal_entity_id: '21920023500014', legal_entity_registry: 'insee_sirene')
yasmine = dpp207_applicant(
  'dem-wallet-clamart@yopmail.com', clamart,
  given_name: 'Yasmine', family_name: 'Registre wallet', job_title: 'Déléguée à la protection des données', phone_number: '0199000140'
)
dpp207_draft(
  yasmine,
  wallet_privacy_policy_url: 'https://www.clamart.fr/confidentialite',
  wallet_support_email: 'prenom.nom@clamart.fr',
  wallet_support_phone: '01 46 62 90 00'
)

paris = dpp207_organization_without_insee_data('21750001600019', insee_consecutive_failures: 0)
lou = dpp207_applicant(
  'dem-wallet-chargement@yopmail.com', paris,
  given_name: 'Lou', family_name: 'Chargement', job_title: 'Chargé de mission numérique', phone_number: '0199000141'
)
dpp207_draft(lou)

clamart_second_establishment = dpp207_organization_without_insee_data('21920023500022', insee_consecutive_failures: 1)
sacha = dpp207_applicant(
  'dem-wallet-sans-sirene@yopmail.com', clamart_second_establishment,
  given_name: 'Sacha', family_name: 'Sans Sirene', job_title: 'Agent', phone_number: '0199000142'
)
dpp207_draft(sacha)

second_company = Organization.find_by!(legal_entity_id: '99900003000018', legal_entity_registry: 'insee_sirene')
noa = dpp207_applicant(
  'dem-wallet-dirigeant-a-verifier@yopmail.com', second_company,
  given_name: 'Noa', family_name: 'Dirigeant à vérifier', job_title: 'Gérant', phone_number: '0199000143'
)
dpp207_draft(noa, wallet_privacy_policy_url: 'https://www.example.com/confidentialite')
