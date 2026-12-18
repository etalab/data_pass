# DPP-208 — étape « Le service » du registre wallet
#
# Comptes :
# - dem-wallet-clamart@yopmail.com (Yasmine, créée par le script de DPP-207) :
#   rouvre son brouillon de la Ville de Clamart et décrit son service à
#   l’étape 2. Clamart porte deux noms dans Sirene : « COMMUNE DE CLAMART »
#   (dénomination) et « MAIRIE » (enseigne).
# - dem-wallet-collegue@yopmail.com : collègue à Clamart, pas besoin de s’y
#   connecter. Il porte « Clamart Libre-service » (identifiant libre-service),
#   en cours de vérification, et le brouillon « Vélo Clamart » (velo-clamart).
# - dem-clamart-annexe@yopmail.com : autre établissement de la commune (même
#   SIREN), pas besoin de s’y connecter. Il porte « Portail famille »
#   (portail-famille), en cours de vérification.
# - dem-secteur-inconnu@yopmail.com : organisation sans fiche Sirene, dont aucun
#   nom de service n’est reconnu.
#
# À vérifier : libre-service et portail-famille sont refusés à Yasmine,
# velo-clamart est accepté ; « Mairie » et « Commune de Clamart » dispensent du
# justificatif du nom, tout autre nom l’exige.

link_attributes = {
  verified: true,
  identity_federator: 'pro_connect',
  identity_provider_uid: IdentityProvider::PRO_CONNECT_IDENTITY_PROVIDER_UID
}

published_by_the_registry = {
  wallet_privacy_policy_url: 'https://www.clamart.fr/confidentialite',
  wallet_support_email: 'contact@clamart.fr',
  wallet_not_registered_elsewhere: true
}

name_proof = lambda do
  {
    io: StringIO.new("%PDF-1.4\n1 0 obj << /Type /Catalog >> endobj\ntrailer << /Root 1 0 R >>\n%%EOF\n"),
    filename: 'justificatif-du-nom.pdf',
    content_type: 'application/pdf'
  }
end

declare_an_intended_use = lambda do |request|
  driving_licence = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')
  use = request.wallet_intended_uses.build(
    name: 'Vérifier la majorité',
    purpose: 'Vérifier que vous avez plus de 18 ans avant de vous louer un vélo.',
    start_date: Date.current + 30
  )
  use.add_rulebook(driving_licence).claim_ids = driving_licence.claims.where(identifier: 'age_over_18').ids
end

applicant_as_every_contact = lambda do |applicant|
  AuthorizationExtensions::Wallet::Contacts::CONTACT_TYPES.each_with_object({}) do |contact_type, contacts|
    AuthorizationExtensions::Wallet::Contacts::DISPLAYED_ATTRIBUTES.each do |attribute|
      contacts[:"#{contact_type}_#{attribute}"] = applicant.public_send(attribute)
    end
  end
end

create_wallet_request = lambda do |applicant, service, under_verification:|
  request = AuthorizationRequest::RegistreWallet.create!(
    form_uid: 'registre-wallet',
    applicant:,
    organization: applicant.current_organization,
    **published_by_the_registry,
    **service
  )
  next request unless under_verification

  request.wallet_service_name_proof.attach(name_proof.call)
  declare_an_intended_use.call(request)
  AuthorizationRequestIdentity.new(request).copy_from_organization
  AssignWalletOrganizationIdentifier.call(authorization_request: request)
  CopyWalletRulebookFormatsToIntendedUses.call(authorization_request: request)
  request.update!(**applicant_as_every_contact.call(applicant), state: 'submitted', last_submitted_at: Time.zone.now)
  request
end

clamart = Organization.find_by!(legal_entity_id: '21920023500014', legal_entity_registry: 'insee_sirene')

colleague = User.create!(
  email: 'dem-wallet-collegue@yopmail.com',
  given_name: 'Camille',
  family_name: 'Collègue wallet',
  job_title: 'Chargé de mission numérique',
  phone_number: '0199000144'
)
colleague.add_to_organization(clamart, current: true, **link_attributes)

create_wallet_request.call(
  colleague,
  {
    wallet_service_name: 'Clamart Libre-service',
    wallet_service_identifier: 'libre-service',
    wallet_service_description: 'Location de vélos en libre-service dans la ville de Clamart.'
  },
  under_verification: true
)

create_wallet_request.call(
  colleague,
  {
    wallet_service_name: 'Vélo Clamart',
    wallet_service_identifier: 'velo-clamart',
    wallet_service_description: 'Brouillon d’un collègue, qui ne réserve pas son identifiant.'
  },
  under_verification: false
)

create_wallet_request.call(
  User.find_by!(email: 'dem-clamart-annexe@yopmail.com'),
  {
    wallet_service_name: 'Portail famille',
    wallet_service_identifier: 'portail-famille',
    wallet_service_description: 'Inscriptions à la cantine et au périscolaire des enfants de Clamart.'
  },
  under_verification: true
)
