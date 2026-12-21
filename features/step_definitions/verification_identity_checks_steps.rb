def open_verification_step(label)
  link = find('#tab-verification-panel nav.fr-sidemenu a', text: label, match: :first, visible: :all)
  return if link['aria-current'] == 'page'

  Capybara.current_driver == Capybara.javascript_driver ? link.click : visit(link[:href])
  expect(page).to have_css('#tab-verification-panel nav.fr-sidemenu a[aria-current="page"]', text: label, visible: :all)
end

def identity_point_section(label)
  open_verification_step(label)
  find('#tab-verification-panel section.wallet-identity-point', text: label, match: :first, visible: :all)
end

def identity_point_labels
  open_verification_step('Vue d’ensemble')
  all('#wallet-identity-overview li[data-point] .wallet-identity-overview__label', visible: :all).map { |title| title.text(:all).strip }
end

Quand('j’ouvre l’onglet « {}»') do |title|
  find('[role="tab"]', exact_text: title.strip).click
end

Quand('je classe le point {string} « Conforme »') do |label|
  within(identity_point_section(label)) do
    choose('Conforme', allow_label_click: true)
    click_on 'Enregistrer le contrôle' unless Capybara.current_driver == Capybara.javascript_driver
  end
end

Quand('je classe le point {string} « Non conforme » avec le motif {string}') do |label, reason|
  within(identity_point_section(label)) do
    choose('Non conforme', allow_label_click: true)
    fill_in 'Motif', with: reason
    if Capybara.current_driver != Capybara.javascript_driver
      click_on 'Enregistrer le contrôle'
    elsif reason.present?
      find_field('Motif').send_keys(:tab)
    end
  end
  click_on 'Suivant' if Capybara.current_driver == Capybara.javascript_driver && reason.blank?
end

Quand('je passe au choix « Conforme » du point {string} avec la flèche du haut, depuis « Non conforme »') do |label|
  within(identity_point_section(label)) do
    choose('Non conforme', allow_label_click: true)
    find_field('Non conforme', visible: :all).send_keys(:up)
    expect(find_field('Conforme', visible: :all)).to be_checked
  end
end

Quand('j’appuie sur Espace sur le choix « Conforme » du point {string}') do |label|
  within(identity_point_section(label)) do
    find_field('Conforme', visible: :all).send_keys(:space)
  end
end

Alors('le point affiché est encore « À vérifier »') do
  expect(page).to have_css('#tab-verification-panel section.wallet-identity-point .wallet-identity-point__head .fr-badge--info', text: 'À vérifier', visible: :all)
end

Alors('l’onglet « Vérification » liste les points {string}') do |labels|
  expect(identity_point_labels).to eq(labels.split(', '))
end

Alors('l’onglet « Vérification » indique pour chaque point « Annexe I, point » suivi de {string}') do |numbers|
  annex_points = all('#wallet-identity-overview li[data-point]', visible: :all).map { |row| row.text(:all)[/Annexe I, point (\d+)/, 1] }

  expect(annex_points).to eq(numbers.split(', '))
end

Alors('tous les points sont « À vérifier »') do
  open_verification_step('Vue d’ensemble')
  states = all('#wallet-identity-overview li[data-point] .fr-badge', visible: :all).map { |badge| badge.text(:all).strip }

  expect(states.uniq).to eq(['À vérifier'])
end

Alors('le point {string} est « {}»') do |label, state|
  expect(identity_point_section(label)).to have_css('.wallet-identity-point__head .fr-badge', exact_text: state.strip, visible: :all)
end

Alors('le bilan des contrôles indique {string}') do |counts|
  open_verification_step('Vue d’ensemble')
  expect(page).to have_css('#wallet-identity-verification-summary', text: counts, visible: :all)
end

Alors('les points portent les badges de source suivants :') do |table|
  table.hashes.each do |row|
    expect(identity_point_section(row['Point'])).to have_css('.wallet-identity-facts .fr-badge', exact_text: row['Source'], visible: :all)
  end
end

Alors('le point {string} porte le badge de source {string}') do |label, source|
  expect(identity_point_section(label)).to have_css('.wallet-identity-facts .fr-badge', exact_text: source, visible: :all)
end

Alors('le point {string} affiche {string}') do |label, text|
  expect(identity_point_section(label).text(:all)).to include(text)
end

Alors('le point {string} contient un lien {string} qui s’ouvre dans un nouvel onglet') do |label, link_text|
  link = identity_point_section(label).find('a', text: link_text, visible: :all)

  expect(link[:target]).to eq('_blank')
  expect(link[:rel]).to include('noopener')
  expect(link.text(:all)).to include('nouvelle fenêtre')
end

Alors('le lien {string} du point {string} mène à la fiche du SIREN de {string}') do |link_text, label, organization_name|
  siren = wallet_registry_request_of(organization_name).organization.siret.first(9)

  expect(identity_point_section(label).find('a', text: link_text, visible: :all)[:href]).to eq("https://annuaire-entreprises.data.gouv.fr/entreprise/#{siren}")
end

Alors('l’onglet « Vérification » affiche {string}') do |text|
  expect(page).to have_css('#tab-verification-panel', text:, visible: :all)
end

Alors('aucun contrôle n’est modifiable') do
  I18n.t('molecules.wallet_registry.identity_point_component.labels').each_value do |label|
    expect(identity_point_section(label)).to have_no_css('form, input[type="radio"], textarea', visible: :all)
  end
end

Alors('l’historique de la demande contient {string}') do |text|
  entries = all('#tab-history-panel ul.authorization-request-events > li', visible: :all).map { |entry| entry.text(:all).squish }

  expect(entries).to include(a_string_including(text))
end

Alors('le champ motif du point {string} est en erreur {string}') do |label, message|
  within(identity_point_section(label)) do
    reason = find_field('Motif')
    error = find('.fr-input-group--error .fr-messages-group', text: message)

    expect(reason[:'aria-describedby']).to include(error[:id])
    expect(page.evaluate_script('document.activeElement.id')).to eq(reason[:id])
  end
end

Alors('le focus est sur le choix « {} » du point {string}') do |choice, label|
  value = { 'Conforme' => 'conforming', 'Non conforme' => 'non_conforming' }.fetch(choice.strip)

  expect(identity_point_section(label)).to have_css(%(input[type="radio"][value="#{value}"]:focus), visible: :all)
end

Sachantque('le service de la demande au registre de {string} s’appelle {string}') do |organization_name, service_name|
  wallet_registry_request_of(organization_name).update!(wallet_service_name: service_name)
end

Sachantque('la demande au registre de {string} est inscrite') do |organization_name|
  wallet_registry_request_of(organization_name).update!(state: 'validated')
end

Sachantque('l’entrepreneur individuel non diffusible {string} a soumis une demande au registre wallet sans site déclaré') do |organization_name|
  organization = FactoryBot.create(:organization, siret: '99900002000019')
  expect(organization.name).to eq(organization_name)

  FactoryBot.create(:authorization_request, :registre_wallet, organization:, state: 'submitted', last_submitted_at: 1.day.ago, wallet_website_url: nil)
end

Quand('le demandeur de {string} a resoumis sa demande avec le site {string}') do |organization_name, website_url|
  request = wallet_registry_request_of(organization_name)
  request.assign_attributes(wallet_website_url: website_url, last_submitted_at: Time.current)
  request.save!(validate: false)
end

Alors('le menu « Vérification » propose {string}') do |labels|
  links = all('#tab-verification-panel nav.fr-sidemenu a', visible: :all).map { |link| link.find('span:first-child', visible: :all).text(:all).strip }

  expect(links).to eq(labels.split(', '))
end

Alors('le bandeau indique {string}') do |text|
  expect(find_by_id('wallet-identity-remaining', visible: :all).text(:all).squish).to include(text)
end

Alors('la vue d’ensemble montre le point {string} « {}»') do |label, state|
  expect(page).to have_css("#wallet-identity-overview li[data-point='#{identity_point_key(label)}'] .fr-badge", exact_text: state.strip, visible: :all)
end

Quand('je choisis l’étape {string} dans le menu') do |label|
  open_verification_step(label)
end

Alors('l’étape courante du menu est {string}') do |label|
  expect(find('#tab-verification-panel nav.fr-sidemenu a[aria-current="page"]', visible: :all).text(:all)).to include(label)
end

Alors('la légende du menu indique {string}') do |entries|
  legend = all('#tab-verification-panel .wallet-identity-legend li', visible: :all).map { |entry| entry.text(:all).strip }

  expect(legend).to eq(entries.split(', '))
end

Alors('la vue d’ensemble affiche {string}') do |text|
  expect(find_by_id('wallet-identity-overview', visible: :all).text(:all).squish).to include(text)
end

Alors('aucun point n’est affiché') do
  expect(page).to have_no_css('section.wallet-identity-point', visible: :all)
end

Alors('le seul point affiché est {string}') do |label|
  expect(page).to have_css('#tab-verification-panel section.wallet-identity-point h3', text: label, visible: :all)

  sections = all('#tab-verification-panel section.wallet-identity-point', visible: :all)

  expect(sections.map { |section| section.find('h3', visible: :all).text(:all).strip }).to eq([label])
end

Alors('l’étape « Décision » affiche {string}') do |text|
  expect(find_by_id('wallet-identity-decision', visible: :all).text(:all).squish).to include(text)
end

Alors('l’étape « Décision » propose « Inscrire l’organisation », désactivé') do
  expect(find_by_id('wallet-identity-decision', visible: :all)).to have_button('Inscrire l’organisation', disabled: true, visible: :all)
end

Alors('le bouton « Enregistrer le contrôle » n’est pas affiché') do
  expect(page).to have_no_button('Enregistrer le contrôle')
end
