# DPP-507 — le nom de famille ne s’affiche plus deux fois
#
# Deux comptes de la Ville de Clamart, chacun avec une demande prête à soumettre :
#
# - dem-wallet-nom-double@yopmail.com (prénom « Natacha DOUBLON », nom
#   « DOUBLON ») : le courriel de réception commence par « Bonjour Natacha Doublon, ».
# - dem-wallet-martin-martin@yopmail.com (prénom et nom « Martin ») : il
#   commence par « Bonjour Martin Martin, ».

clamart = Organization.find_by!(legal_entity_id: '21920023500014', legal_entity_registry: 'insee_sirene')
driving_licence = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')
contacts = AuthorizationExtensions::Wallet::Contacts::CONTACT_TYPES.reduce({}) do |attributes, type|
  attributes.merge("#{type}_given_name": 'Camille', "#{type}_family_name": 'Recette', "#{type}_email": 'camille.recette@yopmail.com', "#{type}_phone_number": '0199000151')
end

[
  ['dem-wallet-nom-double@yopmail.com', 'Natacha DOUBLON', 'DOUBLON', 'Recette nom en double'],
  ['dem-wallet-martin-martin@yopmail.com', 'Martin', 'Martin', 'Recette Martin Martin'],
].each do |email, given_name, family_name, service_name|
  applicant = User.create!(email:, given_name:, family_name:, job_title: 'Chargé de mission numérique', phone_number: '0199000150')
  applicant.add_to_organization(clamart, current: true, verified: true, identity_federator: 'pro_connect', identity_provider_uid: IdentityProvider::PRO_CONNECT_IDENTITY_PROVIDER_UID)

  request = AuthorizationRequest::RegistreWallet.new(
    form_uid: 'registre-wallet',
    applicant:,
    organization: clamart,
    wallet_privacy_policy_url: 'https://www.exemple.fr/confidentialite',
    wallet_support_email: 'support@exemple.fr',
    wallet_not_registered_elsewhere: true,
    wallet_service_name: service_name,
    wallet_service_identifier: service_name.parameterize,
    wallet_service_description: 'Location de vélos en libre-service, avec vérification de la majorité.',
    current_build_step: 'wallet_contacts',
    **contacts
  )
  use = request.wallet_intended_uses.build(name: 'Vérifier la majorité', purpose: 'Vérifier que la personne a plus de 18 ans.', start_date: Date.current + 30)
  use.add_rulebook(driving_licence).claim_ids = driving_licence.claims.where(identifier: 'age_over_18').ids
  request.wallet_service_name_proof.attach(io: Rails.root.join('spec/fixtures/dummy.pdf').open, filename: 'justificatif.pdf', content_type: 'application/pdf')
  request.save!(validate: false)
end
