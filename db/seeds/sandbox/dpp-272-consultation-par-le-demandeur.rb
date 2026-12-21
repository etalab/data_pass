# DPP-272 — consulter sa demande d’enregistrement soumise au registre wallet
#
# Une demande « Recette consultation », soumise par dem-wallet-usages@yopmail.com
# (Noé, Ville de Clamart), en cours de vérification, avec une utilisation
# prévue et deux événements dans l’historique. Le contact technique déclaré est
# dem-dirigeant@yopmail.com, qui appartient à une autre organisation (MGDIS).
#
# Qui voit quoi, en ouvrant l’adresse de la demande (« Mes demandes » pour
# l’auteur, lien direct pour les autres) :
#   - dem-wallet-usages@yopmail.com : l’auteur, il lit la demande en lecture
#     seule, sans bouton d’action ;
#   - dem-commune@yopmail.com : collègue de Clamart, rattachement vérifié, il
#     la lit aussi ;
#   - dem-clamart-non-verifie@yopmail.com : collègue de Clamart au rattachement
#     non vérifié, accès refusé ;
#   - dem-clamart-annexe@yopmail.com : autre établissement de Clamart (même
#     SIREN, autre SIRET), accès refusé ;
#   - dem-epic@yopmail.com : autre organisation, pas contact, accès refusé ;
#   - dem-dirigeant@yopmail.com : contact technique déclaré d’une autre
#     organisation, il la lit.

noe = User.find_by!(email: 'dem-wallet-usages@yopmail.com')
driving_licence = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')
submitted_at = 3.days.ago.change(hour: 11, min: 20)

request = AuthorizationRequest::RegistreWallet.new(
  form_uid: 'registre-wallet',
  applicant: noe,
  organization: noe.current_organization,
  state: 'submitted',
  last_submitted_at: submitted_at,
  wallet_privacy_policy_url: 'https://www.clamart.fr/confidentialite',
  wallet_support_email: 'contact@clamart.fr',
  wallet_not_registered_elsewhere: true,
  wallet_service_name: 'Recette consultation',
  wallet_service_identifier: 'recette-consultation',
  wallet_service_description: 'Réservation des salles municipales par les associations de Clamart.',
  contact_technique_given_name: 'Gaspard',
  contact_technique_family_name: 'Demandeur dirigeant',
  contact_technique_email: 'dem-dirigeant@yopmail.com',
  contact_technique_phone_number: '0199000150'
)
AuthorizationRequestIdentity.new(request).copy_from_organization
request.wallet_service_name_proof.attach(
  io: StringIO.new("%PDF-1.4\n1 0 obj << /Type /Catalog >> endobj\ntrailer << /Root 1 0 R >>\n%%EOF\n"),
  filename: 'justificatif-du-nom.pdf',
  content_type: 'application/pdf'
)
use = request.wallet_intended_uses.build(
  name: 'Vérifier la majorité',
  purpose: 'Vérifier que le demandeur a plus de 18 ans avant de lui louer une salle.',
  start_date: Date.current + 30
)
use.add_rulebook(driving_licence).claim_ids = driving_licence.claims.where(identifier: 'age_over_18').ids
request.save!(validate: false)

AuthorizationRequestEvent.create!(
  name: 'submit',
  user: noe,
  entity: request.changelogs.create!(diff: {}),
  authorization_request: request,
  created_at: submitted_at
)
