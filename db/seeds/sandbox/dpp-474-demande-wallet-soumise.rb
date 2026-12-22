# DPP-474 — pas de « Transférer » sur une demande au registre wallet
#
# Compte : dem-wallet-usages@yopmail.com (Noé), créé par le script de la
# DPP-209. Une demande « Recette soumise », en cours de vérification : sur sa
# page, le demandeur ne voit pas de bouton « Transférer ». Elle apparaît aussi
# dans la liste du vérificateur (verificateur-wallet@yopmail.com).

noe = User.find_by!(email: 'dem-wallet-usages@yopmail.com')
driving_licence = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')
noe_as_every_contact = AuthorizationExtensions::Wallet::Contacts::CONTACT_TYPES.each_with_object({}) do |contact_type, contacts|
  AuthorizationExtensions::Wallet::Contacts::DISPLAYED_ATTRIBUTES.each do |attribute|
    contacts[:"#{contact_type}_#{attribute}"] = noe.public_send(attribute)
  end
end

submitted = AuthorizationRequest::RegistreWallet.new(
  form_uid: 'registre-wallet',
  applicant: noe,
  organization: noe.current_organization,
  state: 'submitted',
  last_submitted_at: Time.zone.now,
  wallet_privacy_policy_url: 'https://www.clamart.fr/confidentialite',
  wallet_support_email: 'contact@clamart.fr',
  wallet_not_registered_elsewhere: true,
  wallet_registration_policy_accepted: true,
  wallet_information_certified: true,
  responsable_application_given_name: 'Camille',
  responsable_application_family_name: 'Martin',
  responsable_application_email: 'camille.martin@clamart.fr',
  responsable_application_phone_number: '01 41 90 90 00',
  contact_technique_given_name: 'Noé',
  contact_technique_family_name: 'Technique',
  contact_technique_email: 'noe.technique@clamart.fr',
  contact_technique_phone_number: '01 41 90 90 01',
  delegue_protection_donnees_given_name: 'Inès',
  delegue_protection_donnees_family_name: 'Protection',
  delegue_protection_donnees_email: 'ines.protection@clamart.fr',
  delegue_protection_donnees_phone_number: '01 41 90 90 02',
  wallet_service_name: 'Recette soumise',
  wallet_service_identifier: 'recette-soumise',
  wallet_service_description: 'Location de vélos en libre-service dans la ville de Clamart.',
  **noe_as_every_contact
)
submitted.wallet_service_name_proof.attach(
  io: StringIO.new("%PDF-1.4\n1 0 obj << /Type /Catalog >> endobj\ntrailer << /Root 1 0 R >>\n%%EOF\n"),
  filename: 'justificatif-du-nom.pdf',
  content_type: 'application/pdf'
)
use = submitted.wallet_intended_uses.build(
  name: 'Vérifier la majorité',
  purpose: 'Vérifier que vous avez plus de 18 ans avant de vous louer un vélo.',
  start_date: Date.current + 30
)
use.add_rulebook(driving_licence).claim_ids = driving_licence.claims.where(identifier: 'age_over_18').ids
submitted.save!
AssignWalletOrganizationIdentifier.call(authorization_request: submitted)
submitted.save!

AuthorizationRequestEvent.create!(name: 'create', user: noe, entity: submitted, authorization_request: submitted, created_at: 1.day.ago)
CreateAuthorizationRequestEventModel.call(
  authorization_request: submitted,
  user: noe,
  event_name: 'submit',
  event_entity: :changelog,
  changelog: CreateAuthorizationRequestChangelog.call(authorization_request: submitted, user: noe).changelog
)
