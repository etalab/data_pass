def wallet_registration_of(organization_name)
  WalletRegistration.find_by!(request_id: wallet_registry_request_of(organization_name).id)
end

Sachantque('la demande au registre de {string} a été inscrite') do |organization_name|
  authorization_request = wallet_registry_request_of(organization_name)
  verifier = FactoryBot.create(:user, :wallet_verifier)

  WalletRegistry::IdentityCheck::POINTS.each do |point|
    RecordWalletIdentityCheck.call!(authorization_request:, user: verifier, identity_check_params: { point:, result: 'conforming', fingerprint: WalletRegistry::IdentityVerification.new(authorization_request).point_for(point).fingerprint })
  end
  RegisterWalletOrganization.call!(authorization_request:, user: verifier)
end

Sachantque('je suis le demandeur de la demande au registre de {string}') do |organization_name|
  user = wallet_registry_request_of(organization_name).applicant

  @current_user_email = user.email
  mock_identity_federators(user)
end

Quand('je consulte l’enregistrement de {string}') do |organization_name|
  visit "/enregistrements/#{wallet_registration_of(organization_name).id}"
end

Quand('je consulte le récapitulatif de la demande au registre de {string}') do |organization_name|
  authorization_request = wallet_registry_request_of(organization_name)

  visit summary_authorization_request_form_path(form_uid: authorization_request.form_uid, id: authorization_request.id)
end

Quand('je consulte l’historique de la demande au registre de {string}') do |organization_name|
  visit authorization_request_events_path(wallet_registry_request_of(organization_name))
end

Quand('je consulte la page {string} de l’enregistrement de {string}') do |page_name, organization_name|
  registration = wallet_registration_of(organization_name)
  paths = {
    'habilitation' => authorization_path(registration),
    'historique de habilitation' => authorization_events_path(registration),
    'habilitations associées' => authorization_related_authorizations_path(registration),
    'habilitations de la demande' => authorization_request_authorizations_path(registration.request),
  }

  visit paths.fetch(page_name)
end

Alors('je suis sur la page de l’enregistrement de {string}') do |organization_name|
  expect(page).to have_current_path("/enregistrements/#{wallet_registration_of(organization_name).id}")
end

Alors('la seule alerte de la page est {string}') do |text|
  alerts = all('.fr-alert', visible: :all)

  expect(alerts.size).to eq(1)
  expect(alerts.first.text(:all)).to include(text)
end

Alors('la page contient le lien {string} vers {string}') do |text, path|
  expect(page).to have_link(text, href: path)
end

Alors('l’historique de l’enregistrement contient {string}') do |text|
  expect(find_by_id('tab-history-panel', visible: :all).text(:all).squish).to include(text)
end

Alors('l’historique de l’enregistrement ne contient pas {string}') do |text|
  expect(find_by_id('tab-history-panel', visible: :all).text(:all)).not_to include(text)
end

Alors('la carte de l’enregistrement de {string} contient {string}') do |organization_name, text|
  expect(find_by_id("wallet-registration-card-#{wallet_registration_of(organization_name).id}")).to have_text(text)
end

Alors('la carte de l’enregistrement de {string} mène à la page de l’enregistrement') do |organization_name|
  registration = wallet_registration_of(organization_name)

  within("#wallet-registration-card-#{registration.id}") do
    expect(page).to have_link("Consulter l’enregistrement de #{registration.name}", href: "/enregistrements/#{registration.id}", normalize_ws: true)
  end
end

Sachantque('je suis un agent avec le rôle {string} sur le registre wallet') do |role|
  user = FactoryBot.build(:user)
  user.grant_role(role.to_sym, 'registre_wallet')
  user.save!

  @current_user_email = user.email
  mock_identity_federators(user)
end

Sachantque('l’enregistrement de {string} est révoqué') do |organization_name|
  wallet_registration_of(organization_name).revoke!
end

Quand('je consulte l’historique d’instruction de la demande au registre de {string}') do |organization_name|
  visit instruction_authorization_request_events_path(wallet_registry_request_of(organization_name))
end

Alors('{string} mène à la demande d’instruction de {string}') do |text, organization_name|
  expect(page).to have_link(text, href: instruction_authorization_request_path(wallet_registry_request_of(organization_name)))
end

Quand('j’ouvre la fenêtre de révocation depuis {string} de {string}') do |origin, organization_name|
  paths = {
    'enregistrement' => new_instruction_authorization_revocation_path(wallet_registration_of(organization_name)),
    'demande' => new_instruction_authorization_request_revocation_path(wallet_registry_request_of(organization_name)),
  }

  visit paths.fetch(origin)
end

Alors('la fenêtre de révocation contient {string}') do |text|
  expect(find('.simple-page-action-wrapper').text.squish).to include(text)
end

Alors('la fenêtre de révocation ne contient pas {string}') do |text|
  expect(find('.simple-page-action-wrapper').text.downcase).not_to include(text)
end

Quand('je confirme la révocation de l’enregistrement') do
  within('.simple-page-action-wrapper') do
    find('textarea').set('L’organisation ne propose plus ce service.')
    click_on 'Révoquer l’enregistrement'
  end
end

Alors('l’enregistrement se termine par les conditions acceptées :') do |table|
  block = all('#tab-registration-panel section.summary-block').last

  expect(block).to have_text('Conditions d’utilisation acceptées')
  table.raw.flatten.each { |condition| expect(block).to have_text(condition) }
end
