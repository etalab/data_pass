# DPP-81 — formulaire « Produits DINUM », précisions sur la nature de l’organisme
#
# Compte : dem-produits-dinum@yopmail.com (Dominique, Ville de Clamart). Côté
# instruction : admin-instructeur@yopmail.com.
#
# Trois demandes, repérables à leur « Nature juridique de votre structure » :
# - « DPP-81 — avec précisions » : validée, les précisions s’affichent sur la
#   demande et sur l’habilitation ;
# - « DPP-81 — sans précisions » : soumise sans le champ, comme les demandes
#   déposées avant ce ticket, rien ne s’affiche ;
# - « DPP-81 — brouillon » : à ouvrir pour voir le nouveau libellé « sous tutelle
#   de l’État » et remplir le champ.

clamart = Organization.find_by!(legal_entity_id: '21920023500014', legal_entity_registry: 'insee_sirene')

applicant = User.create!(
  email: 'dem-produits-dinum@yopmail.com',
  given_name: 'Dominique',
  family_name: 'Produits DINUM',
  job_title: 'Chargé de mission numérique',
  phone_number: '0199000081'
)
applicant.add_to_organization(
  clamart,
  current: true,
  verified: true,
  identity_federator: 'pro_connect',
  identity_provider_uid: IdentityProvider::PRO_CONNECT_IDENTITY_PROVIDER_UID
)

contacts = %w[contact_technique delegue_protection_donnees responsable_traitement].each_with_object({}) do |contact, attributes|
  attributes["#{contact}_given_name"] = 'Dominique'
  attributes["#{contact}_family_name"] = 'Produits DINUM'
  attributes["#{contact}_email"] = applicant.email
end

create_request = lambda do |nature, **attributes|
  AuthorizationRequest::ProduitsDinum.create!(
    form_uid: 'produits_dinum',
    applicant:,
    organization: clamart,
    cadre_juridique_nature: nature,
    cadre_juridique_url: 'https://www.legifrance.gouv.fr',
    **contacts,
    **attributes
  )
end

submit = lambda do |request|
  request.update!(state: 'submitted', last_submitted_at: Time.zone.now)
  request
end

with_precisions = submit.call(
  create_request.call(
    'DPP-81 — avec précisions',
    precisions_nature_organisme: 'Groupement d’intérêt public rattaché au ministère de la Culture.'
  )
)
ApproveAuthorizationRequest.call!(
  authorization_request: with_precisions,
  user: User.find_by!(email: 'admin-instructeur@yopmail.com')
)

submit.call(create_request.call('DPP-81 — sans précisions'))
create_request.call('DPP-81 — brouillon')
