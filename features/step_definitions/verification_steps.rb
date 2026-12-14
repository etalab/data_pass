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
