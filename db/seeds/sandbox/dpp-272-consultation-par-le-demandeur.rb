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
  wallet_registration_policy_accepted: true,
  wallet_information_certified: true,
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
  name: 'create',
  user: noe,
  entity: request,
  authorization_request: request,
  created_at: submitted_at - 1.day
)
AuthorizationRequestEvent.create!(
  name: 'submit',
  user: noe,
  entity: request.changelogs.create!(diff: {}),
  authorization_request: request,
  created_at: submitted_at
)
