# DPP-297 — inscription d’une organisation au registre wallet
#
# Compte : verificateur-wallet@yopmail.com (seeds), menu « Vérification »,
# puis l’onglet « Vérification » de chaque demande. Le bouton « Inscrire
# l’organisation » est dans le menu « Décider », en haut de la page.
#
# Demandes créées déjà soumises, sans passer par le formulaire :
#   - « Médiathèque de l’annexe de recette », demandée par
#     dem-clamart-annexe@yopmail.com : les 8 points sont conformes, le bouton
#     est actif. L’inscription envoie C4 au demandeur et C8 au DPO,
#     ines.protection.mediatheque@yopmail.com ;
#   - « Billetterie de l’établissement public de recette », demandée par
#     dem-epic@yopmail.com : 7 points conformes, « Code pays » reste à
#     vérifier. Le bouton est désactivé et nomme ce point ; le classer
#     conforme active le bouton sans recharger la page.
#
# La « Caisse de recette du registre » de DPP-295 montre le bouton désactivé
# avec un point non conforme et des points à vérifier.

verifier = User.find_by!(email: 'verificateur-wallet@yopmail.com')
driving_licence = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')
minimal_pdf = "%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[]/Count 0>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF\n"

add_contacts = lambda do |request, suffix, phone_prefix|
  {
    responsable_application: %w[Camille Responsable camille.responsable],
    contact_technique: %w[Noé Technique noe.technique],
    delegue_protection_donnees: %w[Inès Protection ines.protection],
  }.each_with_index do |(contact_type, (given_name, family_name, email_local_part)), index|
    request.public_send(:"#{contact_type}_given_name=", given_name)
    request.public_send(:"#{contact_type}_family_name=", family_name)
    request.public_send(:"#{contact_type}_email=", "#{email_local_part}.#{suffix}@yopmail.com")
    request.public_send(:"#{contact_type}_phone_number=", "#{phone_prefix}#{index}")
  end
end

submitted_request = lambda do |email, contacts:, proof_filename:, **attributes|
  applicant = User.find_by!(email:)
  request = AuthorizationRequest::RegistreWallet.new(
    form_uid: 'registre-wallet',
    applicant:,
    organization: applicant.current_organization,
    state: 'submitted',
    last_submitted_at: 2.days.ago.change(hour: 9, min: 40),
    wallet_not_registered_elsewhere: true,
    wallet_registration_policy_accepted: true,
    wallet_information_certified: true,
    wallet_privacy_policy_url: 'https://recette-registre.example.fr/confidentialite',
    wallet_support_email: 'assistance@recette-registre.example.fr',
    **attributes
  )
  AuthorizationRequestIdentity.new(request).copy_from_organization
  use = request.wallet_intended_uses.build(start_date: Date.current, name: 'Vérifier la majorité', purpose: 'Vérifier que l’usager a plus de 18 ans avant de lui ouvrir un compte.')
  use.add_rulebook(driving_licence).claim_ids = driving_licence.claims.where(identifier: 'age_over_18').ids
  add_contacts.call(request, *contacts)
  request.wallet_service_name_proof.attach(io: StringIO.new(minimal_pdf), filename: proof_filename, content_type: 'application/pdf')
  request.save!(validate: false)
  AuthorizationRequestEvent.create!(name: 'create', user: applicant, entity: request, authorization_request: request, created_at: request.last_submitted_at - 1.day)
  AuthorizationRequestEvent.create!(name: 'submit', user: applicant, entity: request.changelogs.create!(diff: {}), authorization_request: request, created_at: request.last_submitted_at)
  request
end

check_all = lambda do |request, except: []|
  (WalletRegistry::IdentityCheck::POINTS - except).each do |point|
    RecordWalletIdentityCheck.call!(authorization_request: request, user: verifier, identity_check_params: { point:, result: 'conforming', fingerprint: WalletRegistry::IdentityVerification.new(request).point_for(point).fingerprint })
  end
end

media_library_request = submitted_request.call(
  'dem-clamart-annexe@yopmail.com',
  wallet_service_name: 'Médiathèque de l’annexe de recette',
  wallet_service_identifier: 'mediatheque-annexe-recette',
  wallet_service_description: 'Inscription à la médiathèque de l’annexe et réservation de documents.',
  wallet_website_url: 'https://www.clamart.fr',
  contacts: %w[mediatheque 019900040],
  proof_filename: 'deliberation-creation-mediatheque-annexe.pdf'
)
check_all.call(media_library_request)

ticketing_request = submitted_request.call(
  'dem-epic@yopmail.com',
  wallet_service_name: 'Billetterie de l’établissement public de recette',
  wallet_service_identifier: 'billetterie-epic-recette',
  wallet_service_description: 'Vente en ligne de billets à tarif réduit pour les jeunes.',
  wallet_website_url: 'https://billetterie-epic-recette.example.fr',
  contacts: %w[billetterie 019900041],
  proof_filename: 'statuts-billetterie-epic-recette.pdf'
)
check_all.call(ticketing_request, except: %w[country_code])
