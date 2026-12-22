Sachantque('je suis un vérificateur du registre wallet') do
  user = FactoryBot.create(:user, :wallet_verifier, email: 'verificateur@gouv.fr')

  @current_user_email = user.email
  mock_identity_federators(user)
end

Quand('mon rôle de vérificateur est retiré') do
  current_user!.update!(roles: [])
end

Sachantque('nous sommes le {string}') do |date|
  travel_to Time.zone.parse("#{date} 12:00")
end

Sachantque('l’organisation {string} a soumis une demande au registre wallet le {string}') do |name, date|
  create_wallet_registry_request(name, state: 'submitted', last_submitted_at: Time.zone.parse("#{date} 10:00"))
end

Sachantque('l’organisation {string} a une demande au registre wallet au statut {string}') do |name, state|
  create_wallet_registry_request(name, state:, last_submitted_at: 1.day.ago)
end

Sachantque('j’ai aussi le rôle de vérificateur du registre wallet') do
  user = User.find_by!(email: @current_user_email)
  user.grant_role(:verifier, 'registre_wallet')
  user.save!
end

Alors('la liste des demandes à vérifier est, dans cet ordre :') do |table|
  headers = all('table thead th').map { |header| header.text.strip }
  rows = all('table tbody tr').map do |row|
    cells = row.all('td').map { |cell| cell.text.strip }
    table.headers.index_with { |header| cells[headers.index { |title| title.start_with?(header) }] }
  end

  expect(rows).to eq(table.hashes)
end

Alors('la ligne {string} porte le badge {string} {string}') do |organization_name, type, label|
  expect(find('table tbody tr', text: organization_name)).to have_css(".fr-badge--#{type}", text: label)
end

Alors('les onglets du tableau de bord sont {string}') do |titles|
  expect(all('[role="tablist"] [role="tab"]').map { |tab| tab.text.strip }).to eq(titles.split(', '))
end

Alors('l’onglet sélectionné est {string}') do |title|
  expect(page).to have_css('[role="tab"][aria-selected="true"]', exact_text: title)
end

Alors('le tableau est contenu dans une zone de défilement du DSFR') do
  expect(page).to have_css('.fr-table > .fr-table__wrapper > .fr-table__container > .fr-table__content > table')
end

Alors('la ligne {string} porte {int} badges au petit format') do |organization_name, count|
  row = find('table tbody tr', text: organization_name)

  expect(row).to have_css('.fr-badge', count:)
  expect(row).to have_css('.fr-badge.fr-badge--sm', count:)
end

Alors('les onglets du tableau de bord ne sont pas dans une grille') do
  expect(page).to have_css('turbo-frame#tabs')
  expect(page).to have_no_css('.fr-grid-row > turbo-frame#tabs')
end

def create_wallet_registry_request(organization_name, attributes)
  organization = FactoryBot.create(:organization)
  organization.update!(insee_payload: { 'etablissement' => { 'uniteLegale' => { 'denominationUniteLegale' => organization_name } } })

  FactoryBot.create(:authorization_request, :registre_wallet, organization:, **attributes)
end

Quand('je consulte la demande au registre de {string}') do |organization_name|
  visit "/verification/registre-wallet/#{wallet_registry_request_of(organization_name).id}"
end

Quand('j’appuie sur la flèche droite depuis l’onglet {string}') do |title|
  tab = find('[role="tab"][data-fr-js-tab-button]', exact_text: title)
  page.evaluate_async_script('requestAnimationFrame(() => requestAnimationFrame(arguments[0]))')
  tab.send_keys(:right)
end

Alors('le panneau affiché contient {string}') do |text|
  expect(page).to have_css('[role="tabpanel"].fr-tabs__panel--selected', text:)
end

Quand('je consulte la demande au registre de {string} depuis la liste') do |organization_name|
  within('table tbody tr', text: organization_name) { click_link_or_button 'Consulter' }
end

Sachantque('la demande au registre de {string} a connu les événements suivants :') do |organization_name, table|
  authorization_request = wallet_registry_request_of(organization_name)

  table.hashes.each do |row|
    given_name, family_name = row['Auteur'].split(' ', 2)

    FactoryBot.create(:authorization_request_event, row['Événement'].to_sym,
      authorization_request:,
      user: FactoryBot.create(:user, given_name:, family_name:),
      created_at: Time.zone.parse(row['Date']))
  end
end

Alors('l’en-tête de la demande contient {string}') do |text|
  expect(page).to have_css('#wallet-registry-request-header', text:)
end

Alors('l’en-tête de la demande a pour sous-titre {string}') do |subtitle|
  within('#wallet-registry-request-header') do
    expect(page).to have_css('h1', text: AuthorizationRequest::RegistreWallet.last.name)
    expect(page).to have_css('h2', exact_text: subtitle)
  end
end

Alors('l’historique de la demande s’intitule {string}') do |title|
  expect(page).to have_css('#tab-history-panel h2', exact_text: title)
end

Alors('les onglets de la demande sont {string}') do |titles|
  expect(all('[role="tablist"] [role="tab"]').map { |tab| tab.text.strip }).to eq(titles.split(', '))
end

Alors('le dossier présente tous les blocs d’une demande au registre') do
  AuthorizationRequest::RegistreWallet.last.definition.blocks.each do |block|
    expect(page).to have_css("section.summary-block[id^='#{block[:name]}_authorization_request']")
  end
end

Alors('le dossier ne propose aucune saisie ni modification') do
  within('[role="tabpanel"]#tab-request-panel') do
    expect(page).to have_no_css('input:not([type="hidden"]):not([disabled]), textarea:not([disabled]), select:not([disabled]), button')
    expect(page).to have_no_link('Modifier')
    expect(page).to have_no_css('form')
  end
end

Alors('l’historique de la demande montre, dans cet ordre :') do |table|
  entries = all('ul.authorization-request-events > li')

  expect(entries.size).to eq(table.hashes.size)
  entries.zip(table.hashes).each do |entry, row|
    expect(entry).to have_text(row['Auteur'])
    expect(entry).to have_text(row['Date'])
  end
end

Alors('l’historique de la demande ne propose aucun lien vers une habilitation') do
  expect(page).to have_no_css('ul.authorization-request-events a')
end

def wallet_registry_request_of(organization_name)
  AuthorizationRequest::RegistreWallet.includes(:organization).find { |request| request.organization.name == organization_name }
end

Sachantque('la demande au registre de {string} est la mienne et attend mes modifications') do |organization_name|
  authorization_request = wallet_registry_request_of(organization_name)
  verifier = User.find_by!(email: @current_user_email)
  verifier.add_to_organization(authorization_request.organization, verified: true, current: true)

  authorization_request.update_columns(applicant_id: verifier.id, state: 'changes_requested') # rubocop:disable Rails/SkipsModelValidations
end

Sachantque('l’organisation {string} a une demande au registre wallet jamais soumise') do |name|
  create_wallet_registry_request(name, state: 'draft', last_submitted_at: nil)
end

Alors('la consultation de la demande au registre de {string} est introuvable') do |organization_name|
  authorization_request = wallet_registry_request_of(organization_name)

  expect { visit "/verification/registre-wallet/#{authorization_request.id}" }.to raise_error(ActiveRecord::RecordNotFound)
end

Sachantque('le justificatif du nom de la demande au registre de {string} est signalé comme malveillant') do |organization_name|
  name_proof = wallet_registry_request_of(organization_name).wallet_service_name_proof.first

  MalwareScan.create!(sha256: SecureRandom.hex(32), attachment: name_proof, safety_state: 'unsafe')
end

Alors('le dossier se termine par les conditions acceptées :') do |table|
  block = all('#tab-request-panel section.summary-block').last

  expect(block).to have_text('Conditions d’utilisation acceptées')
  table.raw.flatten.each { |condition| expect(block).to have_text(condition) }
end

Sachantque('l’organisation {string} a une demande au registre wallet traitée au statut {string} le {string}') do |name, state, date|
  create_processed_wallet_registry_request(name, state, Time.zone.parse("#{date} 10:00"))
end

Sachantque('l’organisation {string} a une demande au registre wallet traitée au statut {string} le {string} à {string}') do |name, state, date, time|
  create_processed_wallet_registry_request(name, state, Time.zone.parse("#{date} #{time}"))
end

Sachantque('l’organisation {string} a, pour deux services, une demande inscrite et une demande rejetée') do |name|
  registered = create_processed_wallet_registry_request(name, 'validated', 2.days.ago)
  rejected = create_processed_wallet_registry_request(name, 'refused', 1.day.ago)
  rejected.update_columns(organization_id: registered.organization_id) # rubocop:disable Rails/SkipsModelValidations
end

Alors('la liste des demandes traitées est, dans cet ordre :') do |table|
  headers = all('table thead th').map { |header| header.text.strip }
  rows = all('table tbody tr').map do |row|
    cells = row.all('td').map { |cell| cell.text.strip }
    table.headers.index_with { |header| cells[headers.index { |title| title.start_with?(header) }] }
  end

  expect(rows).to eq(table.hashes)
end

Alors('la page ne contient pas de tableau') do
  expect(page).to have_no_table
end

def create_processed_wallet_registry_request(organization_name, state, decided_at)
  authorization_request = create_wallet_registry_request(organization_name, state:, last_submitted_at: decided_at - 1.day, wallet_service_name: 'Vélocité Libre-service')
  decision = state == 'refused' ? :refuse : :approve
  FactoryBot.create(:authorization_request_event, decision, authorization_request:, created_at: decided_at)

  authorization_request
end

Quand('j’ouvre la demande du service {string}') do |service_name|
  within('table') { click_link service_name }
end

Quand('j’ouvre l’enregistrement depuis la demande') do
  within('#wallet-registry-request-header') { click_link 'enregistrement E' }
end
