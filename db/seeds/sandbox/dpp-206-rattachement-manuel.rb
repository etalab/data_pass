# DPP-206 — refus des rattachements manuels à l’entrée du registre wallet
#
# Compte : dem-rattachement-manuel@yopmail.com
#   Rattaché à la Ville de Clamart (SIRET 21920023500014) par saisie manuelle
#   du SIRET (`manual: true`, non vérifié), comme après l’ajout d’une
#   organisation par son SIRET depuis le compte.
#
# À vérifier : connecté avec ce compte, l’entrée du registre refuse
# l’organisation et affiche le message du rattachement manuel.

clamart = Organization.find_by!(legal_entity_id: '21920023500014', legal_entity_registry: 'insee_sirene')

applicant = User.create!(
  email: 'dem-rattachement-manuel@yopmail.com',
  given_name: 'Théo',
  family_name: 'Rattachement manuel',
  job_title: 'Chargé de mission numérique',
  phone_number: '0199000126'
)

applicant.add_to_organization(
  clamart,
  current: true,
  verified: false,
  identity_federator: 'pro_connect',
  identity_provider_uid: IdentityProvider::PRO_CONNECT_IDENTITY_PROVIDER_UID
)

applicant.organizations_users.find_by!(organization: clamart).update!(manual: true)
