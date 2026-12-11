# DPP-210 — étape « Les contacts » du registre wallet
#
# Compte : dem-wallet-contacts@yopmail.com (Lou), Ville de Clamart. Quatre
# brouillons, étapes 1 à 3 remplies, à rouvrir depuis « Mes demandes » puis à
# mener jusqu’à l’étape 4 :
#
# - « Recette contacts vierges » : aucun contact, « C’est moi » dans les trois
#   blocs, « Suivant » liste les douze champs à remplir.
# - « Recette contacts remplis » : trois contacts au bon format, « Suivant »
#   mène au récapitulatif, qui les affiche.
# - « Recette contacts à corriger » : nom du responsable « --- », adresse du
#   contact technique sans domaine, téléphone du DPO trop court.
# - « Recette c’est moi » : Lou est déjà le contact technique, « C’est moi »
#   n’est proposé que dans ce bloc.

lou = User.create!(
  email: 'dem-wallet-contacts@yopmail.com',
  given_name: 'Lou',
  family_name: 'Contacts wallet',
  job_title: 'Responsable du numérique',
  phone_number: '0199000146'
)
lou.add_to_organization(
  Organization.find_by!(legal_entity_id: '21920023500014', legal_entity_registry: 'insee_sirene'),
  current: true,
  verified: true,
  identity_federator: 'pro_connect',
  identity_provider_uid: IdentityProvider::PRO_CONNECT_IDENTITY_PROVIDER_UID
)

driving_licence = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')

dpp210_contact = lambda do |contact_type, family_name, given_name, email, phone_number|
  {
    "#{contact_type}_family_name": family_name,
    "#{contact_type}_given_name": given_name,
    "#{contact_type}_email": email,
    "#{contact_type}_phone_number": phone_number
  }
end

complete_contacts = {
  **dpp210_contact.call(:wallet_application_manager, 'Martin', 'Camille', 'camille.martin@clamart.fr', '04 72 00 00 00'),
  **dpp210_contact.call(:contact_technique, 'Lefèvre', 'Jules', 'jules.lefevre@clamart.fr', '+33 (0)4 72 00 00 01'),
  **dpp210_contact.call(:delegue_protection_donnees, 'Durand', 'Alex', 'dpo@clamart.fr', '04.72.00.00.02')
}

dpp210_draft = lambda do |name, identifier, contacts|
  request = AuthorizationRequest::RegistreWallet.new(
    form_uid: 'registre-wallet',
    applicant: lou,
    organization: lou.current_organization,
    wallet_privacy_policy_url: 'https://www.clamart.fr/confidentialite',
    wallet_support_email: 'contact@clamart.fr',
    wallet_not_registered_elsewhere: true,
    wallet_service_name: name,
    wallet_service_identifier: identifier,
    wallet_service_description: 'Location de vélos en libre-service dans la ville de Clamart.',
    **contacts
  )
  request.wallet_service_name_proof.attach(
    io: StringIO.new("%PDF-1.4\n1 0 obj << /Type /Catalog >> endobj\ntrailer << /Root 1 0 R >>\n%%EOF\n"),
    filename: 'justificatif-du-nom.pdf',
    content_type: 'application/pdf'
  )
  use = request.wallet_intended_uses.build(
    name: 'Vérifier la majorité',
    purpose: 'Vérifier que vous avez plus de 18 ans avant de vous louer un vélo.',
    start_date: Date.current + 30
  )
  use.add_rulebook(driving_licence).claim_ids = driving_licence.claims.where(identifier: 'age_over_18').ids
  request.save!
end

dpp210_draft.call('Recette contacts vierges', 'recette-contacts-vierges', {})
dpp210_draft.call('Recette contacts remplis', 'recette-contacts-remplis', complete_contacts)
dpp210_draft.call(
  'Recette contacts à corriger',
  'recette-contacts-a-corriger',
  complete_contacts.merge(
    wallet_application_manager_family_name: '---',
    contact_technique_email: 'jules.lefevre@',
    delegue_protection_donnees_phone_number: '04 72'
  )
)
dpp210_draft.call(
  'Recette c’est moi',
  'recette-c-est-moi',
  dpp210_contact.call(:contact_technique, lou.family_name, lou.given_name, lou.email, nil)
)
