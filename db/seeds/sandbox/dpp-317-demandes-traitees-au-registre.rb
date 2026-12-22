# DPP-317 — onglet « Enregistrements » du vérificateur du registre wallet
#
# Avec verificateur-wallet@yopmail.com, sur /verification/registre-wallet/enregistrements,
# pour COMMUNE DE CLAMART :
#   - « Médiathèque inscrite de recette DPP-317 » : badge « Inscrit », décidée il y a deux jours ;
#   - « Piscine rejetée de recette DPP-317 » : badge « Rejeté », décidée hier, donc au-dessus.
#
# Le rejet n’a pas encore d’écran (DPP-299) : la seconde demande est écrite directement
# à l’état « Rejeté ».

verifier = User.find_by!(email: 'verificateur-wallet@yopmail.com')
applicant = User.find_by!(email: 'dem-clamart-annexe@yopmail.com')
driving_licence = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')

add_contacts = lambda do |request, suffix|
  {
    responsable_application: %w[Camille Responsable camille.responsable],
    contact_technique: %w[Noé Technique noe.technique],
    delegue_protection_donnees: %w[Inès Protection ines.protection],
  }.each_with_index do |(contact_type, (given_name, family_name, email_local_part)), index|
    request.public_send(:"#{contact_type}_given_name=", given_name)
    request.public_send(:"#{contact_type}_family_name=", family_name)
    request.public_send(:"#{contact_type}_email=", "#{email_local_part}.#{suffix}@yopmail.com")
    request.public_send(:"#{contact_type}_phone_number=", "01990003#{index}7")
  end
end

submitted_request = lambda do |service_name, identifier|
  request = AuthorizationRequest::RegistreWallet.new(
    form_uid: 'registre-wallet',
    applicant:,
    organization: applicant.current_organization,
    state: 'submitted',
    last_submitted_at: 4.days.ago.change(hour: 10, min: 0),
    wallet_not_registered_elsewhere: true,
    wallet_registration_policy_accepted: true,
    wallet_information_certified: true,
    wallet_privacy_policy_url: 'https://recette-registre.example.fr/confidentialite',
    wallet_support_email: 'assistance@recette-registre.example.fr',
    wallet_service_name: service_name,
    wallet_service_identifier: identifier,
    wallet_service_description: 'Service municipal proposé aux habitants de la commune.',
    wallet_website_url: 'https://www.clamart.fr'
  )
  AuthorizationRequestIdentity.new(request).copy_from_organization
  use = request.wallet_intended_uses.build(start_date: Date.current, name: 'Vérifier la majorité', purpose: 'Vérifier que l’usager a plus de 18 ans avant de lui ouvrir un compte.')
  use.add_rulebook(driving_licence).claim_ids = driving_licence.claims.where(identifier: 'age_over_18').ids
  add_contacts.call(request, identifier)
  request.wallet_service_name_proof.attach(io: Rails.root.join('spec/fixtures/dummy.pdf').open, filename: "deliberation-#{identifier}.pdf", content_type: 'application/pdf')
  request.save!(validate: false)
  AuthorizationRequestEvent.create!(name: 'create', user: applicant, entity: request, authorization_request: request, created_at: request.last_submitted_at - 1.day)
  AuthorizationRequestEvent.create!(name: 'submit', user: applicant, entity: request.changelogs.create!(diff: {}), authorization_request: request, created_at: request.last_submitted_at)
  request
end

check = lambda do |request, point, result, reason = nil|
  fingerprint = WalletRegistry::IdentityVerification.new(request).point_for(point).fingerprint
  RecordWalletIdentityCheck.call!(authorization_request: request, user: verifier, identity_check_params: { point:, result:, reason:, fingerprint: }.compact)
end

registered = submitted_request.call('Médiathèque inscrite de recette DPP-317', 'mediatheque-dpp-317')
WalletRegistry::IdentityCheck::POINTS.each { |point| check.call(registered, point, 'conforming') }
RegisterWalletOrganization.call!(authorization_request: registered, user: verifier)
AuthorizationRequestEvent.find_by!(name: 'approve', authorization_request: registered).update!(created_at: 2.days.ago)

rejected = submitted_request.call('Piscine rejetée de recette DPP-317', 'piscine-dpp-317')
*conforming_points, rejected_point = WalletRegistry::IdentityCheck::POINTS
conforming_points.each { |point| check.call(rejected, point, 'conforming') }
check.call(rejected, rejected_point, 'non_conforming', 'Le site du service est injoignable.')
rejected.update_columns(state: 'refused') # rubocop:disable Rails/SkipsModelValidations
denial = DenialOfAuthorization.create!(authorization_request: rejected, reason: 'Le site du service est injoignable.')
AuthorizationRequestEvent.create!(name: 'refuse', user: verifier, entity: denial, authorization_request: rejected, created_at: 1.day.ago)
