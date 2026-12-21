# DPP-296 — consultation d’une demande au registre wallet par le vérificateur
#
# Compte : verificateur-wallet@yopmail.com (seeds), menu « Vérification ».
#
# Demandes créées déjà soumises, sans passer par le formulaire, pour dater
# leurs événements :
#   - « Billetterie Jeunes de recette », ÉTABLISSEMENT PUBLIC DE RECETTE DU REGISTRE,
#     demandée par dem-epic@yopmail.com : soumise il y a deux jours, en cours
#     de vérification, une utilisation prévue (vérifier l’âge avec le permis
#     de conduire mobile), deux événements dans l’historique (création, soumission) ;
#   - « Location de vélos MGDIS », MGDIS, demandée par
#     dem-dirigeant@yopmail.com : soumise, renvoyée en modification par le
#     vérificateur, puis soumise de nouveau. Deux utilisations prévues
#     (identité avec la PID, âge avec le permis). L’historique montre quatre
#     événements, du plus récent au plus ancien, avec l’auteur et l’heure.
#
# À vérifier : ouvrir chaque demande depuis la liste, lire l’onglet
# « Demande » (organisation, service, utilisations prévues, contacts) sans
# pouvoir rien modifier, puis l’onglet « Historique ». Connecté avec
# instructeur-apie@yopmail.com, l’adresse d’une de ces demandes est refusée.

verifier = User.find_by!(email: 'verificateur-wallet@yopmail.com')
rulebooks = WalletRegistry::Rulebook.available.index_by(&:identifier)

add_intended_use = lambda do |request, rulebook_identifier, claim_identifiers, **use_attributes|
  rulebook = rulebooks.fetch(rulebook_identifier)
  use = request.wallet_intended_uses.build(start_date: Date.current, **use_attributes)
  use.add_rulebook(rulebook).claim_ids = rulebook.claims.where(identifier: claim_identifiers).ids
end

add_contacts = lambda do |request, domain, phone_prefix|
  {
    wallet_application_manager: %w[Camille Responsable camille.responsable],
    contact_technique: %w[Noé Technique noe.technique],
    delegue_protection_donnees: %w[Inès Protection ines.protection],
  }.each_with_index do |(contact_type, (given_name, family_name, email_local_part)), index|
    request.public_send(:"#{contact_type}_given_name=", given_name)
    request.public_send(:"#{contact_type}_family_name=", family_name)
    request.public_send(:"#{contact_type}_email=", "#{email_local_part}@#{domain}")
    request.public_send(:"#{contact_type}_phone_number=", "#{phone_prefix}#{index}")
  end
end

submitted_request = lambda do |email, submitted_at, **attributes, &fill|
  applicant = User.find_by!(email:)
  request = AuthorizationRequest::RegistreWallet.new(
    form_uid: 'registre-wallet',
    applicant:,
    organization: applicant.current_organization,
    state: 'submitted',
    last_submitted_at: submitted_at,
    wallet_not_registered_elsewhere: true,
    wallet_registration_policy_accepted: true,
    wallet_information_certified: true,
    **attributes
  )
  AuthorizationRequestIdentity.new(request).copy_from_organization
  fill.call(request)
  request.save!(validate: false)
  request
end

record_creation = lambda do |request, at|
  AuthorizationRequestEvent.create!(
    name: 'create',
    user: request.applicant,
    entity: request,
    authorization_request: request,
    created_at: at
  )
end

record_submission = lambda do |request, at|
  AuthorizationRequestEvent.create!(
    name: 'submit',
    user: request.applicant,
    entity: request.changelogs.create!(diff: {}),
    authorization_request: request,
    created_at: at
  )
end

public_body_request = submitted_request.call(
  'dem-epic@yopmail.com', 2.days.ago.change(hour: 10, min: 15),
  wallet_service_name: 'Billetterie Jeunes de recette',
  wallet_service_identifier: 'billetterie-jeunes-recette',
  wallet_service_description: 'Réservation d’offres culturelles à tarif réduit pour les jeunes de 18 à 25 ans.',
  wallet_privacy_policy_url: 'https://recette-registre.example.fr/confidentialite',
  wallet_website_url: 'https://recette-registre.example.fr',
  wallet_support_email: 'assistance@recette-registre.example.fr'
) do |request|
  add_intended_use.call(
    request, 'mdl', %w[age_over_18],
    name: 'Vérifier la majorité',
    purpose: 'Vérifier que l’usager a plus de 18 ans avant d’ouvrir son compte.'
  )
  add_contacts.call(request, 'recette-registre.example.fr', '019900020')
end
record_creation.call(public_body_request, public_body_request.last_submitted_at - 1.day)
record_submission.call(public_body_request, public_body_request.last_submitted_at)

first_submission_at = 6.days.ago.change(hour: 9, min: 30)
resubmission_at = 1.day.ago.change(hour: 16, min: 5)
executive_request = submitted_request.call(
  'dem-dirigeant@yopmail.com', resubmission_at,
  wallet_service_name: 'Location de vélos MGDIS',
  wallet_service_identifier: 'location-velos-mgdis',
  wallet_service_description: 'Location de vélos à assistance électrique pour les salariés des entreprises partenaires.',
  wallet_privacy_policy_url: 'https://www.mgdis.fr/confidentialite',
  wallet_website_url: 'https://www.mgdis.fr',
  wallet_support_url: 'https://www.mgdis.fr/assistance',
  wallet_support_phone: '02 97 68 18 28'
) do |request|
  add_intended_use.call(
    request, 'pid', %w[family_name given_name birth_date],
    name: 'Identifier le locataire',
    purpose: 'Rattacher le contrat de location à l’identité du salarié.'
  )
  add_intended_use.call(
    request, 'mdl', %w[age_over_18],
    name: 'Vérifier la majorité',
    purpose: 'Réserver la location aux salariés majeurs.'
  )
  add_contacts.call(request, 'mgdis.fr', '019900021')
end
record_creation.call(executive_request, first_submission_at - 1.day)
record_submission.call(executive_request, first_submission_at)
AuthorizationRequestEvent.create!(
  name: 'request_changes',
  user: verifier,
  entity: InstructorModificationRequest.create!(
    authorization_request: executive_request,
    reason: 'Le site internet déclaré ne mentionne pas le service : ajoutez une page qui le présente.'
  ),
  authorization_request: executive_request,
  created_at: 4.days.ago.change(hour: 14, min: 40)
)
record_submission.call(executive_request, resubmission_at)
