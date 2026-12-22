# DPP-470, DPP-473, DPP-475, DPP-477 — une organisation déjà inscrite au registre wallet
#
# « Ludothèque inscrite de recette » (COMMUNE DE CLAMART), inscrite par
# verificateur-wallet@yopmail.com :
#   - avec dem-clamart-annexe@yopmail.com : onglet « Mes enregistrements » du
#     tableau de bord, page de l’enregistrement, demande sans onglet
#     « Habilitations », historique « Registre wallet a validé la demande. » ;
#   - avec verificateur-wallet@yopmail.com : onglet « Vérification » d’une
#     demande inscrite, avec une seule alerte.
#
# Pour l’arrivée sur l’enregistrement juste après l’inscription (DPP-477) et
# le bouton « Décider » (DPP-470), inscrire la « Médiathèque de l’annexe de
# recette » de DPP-297.

verifier = User.find_by!(email: 'verificateur-wallet@yopmail.com')
applicant = User.find_by!(email: 'dem-clamart-annexe@yopmail.com')
driving_licence = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')
minimal_pdf = "%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[]/Count 0>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF\n"

request = AuthorizationRequest::RegistreWallet.new(
  form_uid: 'registre-wallet',
  applicant:,
  organization: applicant.current_organization,
  state: 'submitted',
  last_submitted_at: 3.days.ago.change(hour: 10, min: 15),
  wallet_not_registered_elsewhere: true,
  wallet_registration_policy_accepted: true,
  wallet_information_certified: true,
  wallet_privacy_policy_url: 'https://recette-registre.example.fr/confidentialite',
  wallet_support_email: 'assistance@recette-registre.example.fr',
  wallet_service_name: 'Ludothèque inscrite de recette',
  wallet_service_identifier: 'ludotheque-inscrite-recette',
  wallet_service_description: 'Prêt de jeux de société aux habitants de la commune.',
  wallet_website_url: 'https://www.clamart.fr',
  wallet_registration_policy_accepted: true,
  wallet_information_certified: true
)
AuthorizationRequestIdentity.new(request).copy_from_organization

use = request.wallet_intended_uses.build(start_date: Date.current, name: 'Vérifier la majorité', purpose: 'Vérifier que l’usager a plus de 18 ans avant de lui ouvrir un compte.')
use.add_rulebook(driving_licence).claim_ids = driving_licence.claims.where(identifier: 'age_over_18').ids

%i[responsable_application contact_technique delegue_protection_donnees].each_with_index do |contact_type, index|
  request.public_send(:"#{contact_type}_given_name=", 'Camille')
  request.public_send(:"#{contact_type}_family_name=", 'Recette')
  request.public_send(:"#{contact_type}_email=", "#{contact_type}.ludotheque@yopmail.com")
  request.public_send(:"#{contact_type}_phone_number=", "01990004#{index}5")
end

request.wallet_service_name_proof.attach(io: StringIO.new(minimal_pdf), filename: 'deliberation-ludotheque.pdf', content_type: 'application/pdf')
request.save!(validate: false)
AuthorizationRequestEvent.create!(name: 'create', user: applicant, entity: request, authorization_request: request, created_at: request.last_submitted_at - 1.day)
AuthorizationRequestEvent.create!(name: 'submit', user: applicant, entity: request.changelogs.create!(diff: {}), authorization_request: request, created_at: request.last_submitted_at)

WalletRegistry::IdentityCheck::POINTS.each do |point|
  RecordWalletIdentityCheck.call!(authorization_request: request, user: verifier, identity_check_params: { point:, result: 'conforming', fingerprint: WalletRegistry::IdentityVerification.new(request).point_for(point).fingerprint })
end
RegisterWalletOrganization.call!(authorization_request: request, user: verifier)
