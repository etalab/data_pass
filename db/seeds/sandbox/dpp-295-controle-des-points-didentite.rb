# DPP-295 — contrôle à la main des points d’identité d’une demande au registre wallet
#
# Compte : verificateur-wallet@yopmail.com (seeds), menu « Vérification »,
# puis l’onglet « Vérification » de chaque demande.
#
# Demandes créées déjà soumises, sans passer par le formulaire :
#   - « Atelier vélo Basile », RECETTE-AVECADRESSE BASILE, demandée par
#     dem-nd-avec-adresse@yopmail.com : entrepreneur individuel non diffusible,
#     sans site déclaré, nom de service absent de Sirene avec un justificatif.
#     Nom officiel et adresse « Sirene, diffusion partielle », nom du service
#     « Déclaré, avec justificatif », aide « Aucun site déclaré ». Tous les
#     points à vérifier ;
#   - « Caisse de recette du registre », CAISSE DE RECETTE DU REGISTRE,
#     demandée par dem-caisse@yopmail.com : nom du service trouvé dans Sirene,
#     site déclaré. Trois points déjà classés par le vérificateur : nom
#     officiel et SIREN conformes, site non conforme avec un motif. Le bilan
#     compte 2 conformes, 1 non conforme, 5 à vérifier ; l’historique trace
#     les trois choix ;
#   - « Portail de l’annexe de recette », établissement secondaire de Clamart,
#     demandée par dem-clamart-annexe@yopmail.com : tous les points conformes,
#     puis organisation inscrite. L’onglet est en lecture seule.
#
# La demande « Billetterie Jeunes de recette » de DPP-296 montre une demande
# sans aucun contrôle.

verifier = User.find_by!(email: 'verificateur-wallet@yopmail.com')
driving_licence = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')
minimal_pdf = "%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[]/Count 0>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF\n"

submitted_request = lambda do |email, **attributes|
  applicant = User.find_by!(email:)
  request = AuthorizationRequest::RegistreWallet.new(
    form_uid: 'registre-wallet',
    applicant:,
    organization: applicant.current_organization,
    state: 'submitted',
    last_submitted_at: 1.day.ago.change(hour: 11, min: 20),
    wallet_not_registered_elsewhere: true,
    wallet_privacy_policy_url: 'https://recette-registre.example.fr/confidentialite',
    wallet_support_email: 'assistance@recette-registre.example.fr',
    **attributes
  )
  AuthorizationRequestIdentity.new(request).copy_from_organization
  use = request.wallet_intended_uses.build(start_date: Date.current, name: 'Vérifier la majorité', purpose: 'Vérifier que l’usager a plus de 18 ans avant de lui ouvrir un compte.')
  use.add_attestation(driving_licence).selected_claim_ids = driving_licence.claims.where(identifier: 'age_over_18').ids
  request.save!(validate: false)
  AuthorizationRequestEvent.create!(name: 'submit', user: applicant, entity: request.changelogs.create!(diff: {}), authorization_request: request, created_at: request.last_submitted_at)
  request
end

check = lambda do |request, point, result, reason = nil|
  RecordWalletIdentityCheck.call!(authorization_request: request, user: verifier, identity_check_params: { point:, result:, reason: })
end

individual_entrepreneur_request = submitted_request.call(
  'dem-nd-avec-adresse@yopmail.com',
  wallet_service_name: 'Atelier vélo Basile',
  wallet_service_identifier: 'atelier-velo-basile',
  wallet_service_description: 'Réparation et location de vélos à la journée pour les particuliers.'
)
individual_entrepreneur_request.wallet_service_name_proof.attach(io: StringIO.new(minimal_pdf), filename: 'extrait-immatriculation-atelier-velo-basile.pdf', content_type: 'application/pdf')

fund_request = submitted_request.call(
  'dem-caisse@yopmail.com',
  wallet_service_name: 'Caisse de recette du registre',
  wallet_service_identifier: 'caisse-recette-registre',
  wallet_service_description: 'Espace en ligne des assurés pour consulter leurs remboursements.',
  wallet_website_url: 'https://caisse-recette-registre.example.fr'
)
check.call(fund_request, 'legal_name', 'conforming')
check.call(fund_request, 'siren', 'conforming')
check.call(fund_request, 'website', 'non_conforming', 'Le site ne mentionne ni la caisse ni son SIREN, et reprend la charte d’un autre organisme.')

annex_request = submitted_request.call(
  'dem-clamart-annexe@yopmail.com',
  wallet_service_name: 'Portail de l’annexe de recette',
  wallet_service_identifier: 'portail-annexe-recette',
  wallet_service_description: 'Inscriptions aux activités de l’annexe de la mairie.',
  wallet_website_url: 'https://www.clamart.fr'
)
WalletRegistry::IdentityCheck::POINTS.each { |point| check.call(annex_request, point, 'conforming') }
annex_request.update_columns(state: 'validated') # rubocop:disable Rails/SkipsModelValidations
