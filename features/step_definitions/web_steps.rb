Quand("je me rends sur la page d'accueil") do
  visit root_path
end

Quand('je me rends sur le chemin {string}') do |string|
  visit string
end

Alors('il y a un titre contenant {string}') do |text|
  expect(page).to have_css('h1, p.fr-h2, h2, table caption', text:)
end

Alors('je suis sur la page {string}') do |text|
  step "il y a un titre contenant \"#{text}\""
end

Alors("il n'y a pas de titre contenant {string}") do |text|
  expect(page).to have_no_css('h1, p.fr-h2, h2, table caption', text:)
end

Quand(/je clique sur (le (?:dernier|premier) )?"([^"]+)"\s*$/) do |position, label|
  case position
  when 'le dernier '
    page.all('a', text: label).last.click
  when 'le premier '
    page.first('a', text: label).click
  else
    if javascript?
      element = find(:link_or_button, label)
      wait_for_dsfr_collapse_button(element)
      element.trigger('click')
    else
      click_link_or_button(label)
    end
  end
rescue Capybara::ElementNotFound
  find(:element, 'aria-label': label, visible: :visible).click
end

Quand('je clique sur {string} et confirme dans la modale') do |label|
  modal_content = 'turbo-frame#main-modal-content'
  3.times do
    break if has_css?(modal_content, visible: :visible, wait: false)

    find('a[aria-controls="main-modal"]', text: label).click
    break if has_css?(modal_content, visible: :visible, wait: 2)
  end
  within(modal_content) do
    click_link_or_button label
  end
  expect(page).to have_no_css(modal_content, wait: 5)
end

Alors('la page contient {string}') do |content|
  expect(page).to have_text(content, normalize_ws: true)
end

Alors('la page contient un lien vers {string}') do |domain|
  expect(page).to have_link(nil, href: /#{domain}/)
end

Alors('la page ne contient aucun lien vers {string}') do |domain|
  expect(page).to have_no_link(nil, href: /#{domain}/)
end

Alors('la page ne contient pas {string}') do |content|
  expect(page).to have_no_text(content)
end

Alors('la page contient {string} dans la rangée {string} du tableau {string}') do |content, row, caption|
  expect(page).to have_table(caption, with_rows: [row, content])
end

Alors('le tableau {string} contient') do |caption, table|
  expect(page).to have_table(caption, with_rows: table.rows)
end

Alors('le titre de la page contient {string}') do |text|
  expect(page.title.gsub('  ', ' ')).to include text
end

Alors('le titre de la page est {string}') do |expected_title|
  actual_title = page.title.gsub(/\s+/, ' ').strip
  expect(actual_title).to eq(expected_title)
end

Quand('je remplis {string} avec {string}') do |label, value|
  fill_in label, with: value, wait: true
end

Quand('je remplis {string} avec le fichier {string}') do |label, path|
  attach_file(label, Rails.root.join(path).to_s)
end

Quand('je clique sur {string} dans la rangée {string}') do |link, row|
  within('tr', text: row) do
    click_link_or_button(link)
  end
end

Quand('je sélectionne {string} pour {string}') do |option, name|
  if javascript?
    select(option, from: name).trigger('click')
  else
    select option, from: name
  end
end

Quand('je sélectionne la première option pour {string}') do |name|
  unempty_option = find(:select, name).all('option').find { |option| option.value.present? }

  if javascript?
    select(unempty_option.text, from: name).trigger('click')
  else
    select(unempty_option.text, from: name)
  end
end

Quand('je sélectionne le filtre {string} pour {string}') do |option, name|
  if javascript?
    select(option, from: name).trigger('click')
  else
    select option, from: name
  end
end

Quand('je sélectionne {string} dans le multi-select {string}') do |option, label|
  label_element = find('label', text: label)
  container = label_element.find(:xpath, '..')

  if javascript?
    # With JavaScript: interact with the enhanced component
    multiselect = container.find('.dsfrx-multiselect')
    dropdown = multiselect.find('.dsfrx-multiselect__wrapper', visible: :all)
    multiselect.find('.fr-select[role="combobox"]').click if dropdown[:class].include?('fr-hidden')
    multiselect.find('.dsfrx-multiselect__item', text: option).click
  else
    # Without JavaScript: use the native <select multiple> element
    native_select = container.find('.dsfrx-multiselect__native', visible: :all)
    native_select.select(option)
  end
end

Quand('je réinitialise le multi-select {string}') do |label|
  label_element = find('label', text: label)
  container = label_element.find(:xpath, '..')

  if javascript?
    # With JavaScript: use the "Tout désélectionner" button
    multiselect = container.find('.dsfrx-multiselect')
    dropdown = multiselect.find('.dsfrx-multiselect__wrapper', visible: :all)
    multiselect.find('.fr-select[role="combobox"]').click if dropdown[:class].include?('fr-hidden')
    multiselect.find('.fr-btn--select-all').click
  else
    # Without JavaScript: unselect all options from native select
    native_select = container.find('.dsfrx-multiselect__native', visible: :all)
    native_select.all('option:checked', visible: :all).each do |option|
      native_select.unselect(option.text)
    end
  end
end

Quand('je choisis {string}') do |option|
  if javascript?
    find('label', text: option, visible: :visible).trigger('click')
  else
    choose option
  end
end

Quand('je coche {string}') do |label|
  if javascript?
    find('label', text: label, visible: :all).trigger('click')
  else
    label = find('label', text: label, visible: :all)
    find_by_id(label[:for]).set(true)
  end
end

Quand('je supprime le document {string}') do |document_name|
  if javascript?
    within('.file-with-remove-button', text: document_name) do
      find('button', text: 'Supprimer', visible: :all).trigger('click')
    end
  else
    within('.file-with-remove-button', text: document_name) do
      click_button(text: 'Supprimer')
    end
  end
end

Alors('{string} est coché') do |label|
  expect(page).to have_checked_field(label, visible: :all)
end

Alors('{string} est coché et non modifiable') do |label|
  expect(page).to have_checked_field(label, visible: :all, disabled: true)
end

Alors('les données proposées sont dans les états suivants :') do |table|
  states = all('input[type="checkbox"][name$="[scopes][]"]', visible: :all).to_h do |checkbox|
    state = checkbox.checked? ? 'cochée' : 'décochée'
    state += ' et non modifiable' if checkbox.disabled?

    [checkbox.value, state]
  end

  expect(states).to eq(table.rows_hash)
end

Alors('je peux voir dans le tableau {string}') do |caption, table|
  expect(page).to have_table(caption, with_rows: table.rows)
end

Alors('je peux voir dans le tableau {string} dans cet ordre :') do |caption, table_data|
  within_table(caption) do
    table_data.rows.each_with_index do |row, row_number|
      row.each_with_index do |cel, cel_number|
        expect(find("tr[#{row_number + 1}]/td[#{cel_number + 1}]")).to have_text(cel)
      end
    end
  end
end

Alors("il n'y a pas de bouton {string}") do |label|
  element_found = page.has_button?(label) || page.has_link?(label)

  expect(element_found).to be_falsey, "Expected to not find a button or link with the label '#{label}', found at least one"
end

Alors('il y a un bouton {string}') do |label|
  expect(page).to have_button(label)
rescue RSpec::Expectations::ExpectationNotMetError
  expect(page).to have_link(label)
end

Alors('il y a un message de succès contenant {string}') do |text|
  expect(page).to have_css('.fr-alert.fr-alert--success, .tiny-alert.tiny-alert--success', text:)
end

Alors("il y a un message d'erreur contenant {string}") do |text|
  expect(page).to have_css('.fr-alert.fr-alert--error, .tiny-alert.tiny-alert--error, .fr-notice.fr-notice--alert', text:)
end

Alors("il y a un message d'attention contenant {string}") do |text|
  expect(page).to have_css('.fr-alert.fr-alert--warning, .tiny-alert.tiny-alert--warning, .fr-notice.fr-notice--warning', text:)
end

Alors("il y a un message d'info contenant {string}") do |text|
  expect(page).to have_css('.fr-alert.fr-alert--info, .tiny-alert.tiny-alert--info, .fr-notice.fr-notice--info', text:)
end

Alors("il n'y a pas de message d'alerte contenant {string}") do |text|
  expect(page).to have_no_css('.fr-alert, .tiny-alert, .fr-notice', text:)
end

Alors('il y a une mise en avant contenant {string}') do |text|
  expect(page).to have_css('.fr-callout', text:)
end

Alors('il y a au moins une erreur sur un champ') do
  expect(page).to have_css('.fr-input-group.fr-input-group--error')
end

Alors('il y a une erreur {string} sur le champ {string}') do |error, field|
  node = find_field(field).find(:xpath, '..')
  expect(node).to have_css('.fr-error-text', text: error)
end

Quand(/wait (\d+)/) do |seconds|
  sleep seconds.to_i
end

Quand('je rafraîchis la page') do
  visit current_path
end

Quand(/je vais sur la page (des |du |de la |de mon )?(.*)/) do |_, page_name|
  visit "/#{page_name.tr(' ', '-')}"
end

Quand(/je me rends sur mon tableau de bord instructeur.?(demandes|habilitations)?$/) do |tab|
  tab ||= 'demandes'
  visit instruction_dashboard_show_path(id: tab)
end

Quand(/je me rends sur mon tableau de bord(?: demandeur)?.?(demandes|habilitations)?$/) do |tab|
  if tab
    visit dashboard_show_path(id: tab)
  else
    visit dashboard_path
  end
end

# rubocop:disable-next Lint/Debugger
Quand('je montre la page') do
  save_and_open_page
end

Alors("il n'y a pas de champ éditable") do
  all('input').each do |input|
    expect(input).to be_readonly if %w[hidden checkbox].exclude?(input[:type])
  end
end

# https://rubular.com/r/xHZlGXKvtnqUvz
Alors(/je vois( au moins)? (\d+) (tuiles?|cartes?)(?: "([^"]+)")?/) do |at_least, count, kind, text|
  kind_to_selector = {
    'tuile' => '.fr-tile',
    'carte' => '.fr-card',
  }

  css = kind_to_selector[kind.singularize]

  options = if at_least.present?
              { minimum: count.to_i }
            else
              { count: count.to_i }
            end

  options[:text] = text if text.present?

  expect(page).to have_css(css, **options)
end

Alors('il y a un badge {string}') do |text|
  expect(page).to have_css('.fr-badge', text:)
end

Alors('il y a {int} badges {string}') do |int, text|
  expect(page).to have_css('.fr-badge', text:, count: int)
end

Alors("il n'y a pas de badge {string}") do |text|
  expect(page).to have_no_css('.fr-badge', text:)
end

Alors('la page contient le logo du fournisseur de données {string}') do |authorization_definition|
  provider_logo = find_authorization_definition_from_name(authorization_definition).provider.name
  expect(page).to have_xpath("//img[contains(@alt, \"#{provider_logo}\")]")
end

Alors('je ne peux pas cocher {string}') do |checkbox_label|
  checkbox_id = "##{find('label', text: checkbox_label)[:for]}"

  expect(page.find(checkbox_id, visible: :all)[:disabled]).to be_truthy, "Expected checkbox '#{checkbox_label}' to be disabled"
end

Alors('je peux cocher {string}') do |checkbox_label|
  checkbox_id = "##{find('label', text: checkbox_label)[:for]}"

  expect(page.find(checkbox_id, visible: :all)[:disabled]).to be_in([nil, false]), "Expected checkbox '#{checkbox_label}' to be enabled"
end

Alors('un champ contient {string}') do |text|
  expect(all('input').any? { |input| input.value == text }).to be_truthy, "Expected to find a field with value '#{text}'"
end

Alors('le champ {string} contient {string}') do |label, text|
  expect(page).to have_field(label, with: text)
end

Alors('le champ {string} est rempli') do |label|
  expect(page).to have_field(label, with: /.+/)
end

Et('je peux voir le bouton {string} grisé et désactivé') do |string|
  expect(page).to have_css('button[disabled]', text: string)
end

Alors('il y a un lien vers {string}') do |url|
  expect(page).to have_link(href: url)
end

Alors('le lien de téléchargement de pièce jointe est désactivé') do
  expect(page).to have_css('a[aria-disabled="true"]', text: 'dummy.pdf')
end

Quand("j'ouvre l'accordéon {string}") do |accordion_title|
  find('.fr-accordion__btn', text: accordion_title).click
end

Quand('je me rends sur la page de connexion') do
  visit connexion_path
end

Alors('je suis sur la page de connexion') do
  expect(page).to have_current_path(connexion_path, ignore_query: true)
end

Alors('je suis sur mon tableau de bord') do
  expect(page).to have_current_path(%r{\A/tableau-de-bord})
end

Alors('le champ {string} a une indication contenant {string}') do |label, hint|
  expect(page).to have_css("label[for='#{find_field(label)[:id]}'] .fr-hint-text", text: hint)
end

Alors('le panneau d’aide {string} contient {string}') do |title, help_text|
  panel_id = find_button(title)['aria-controls']

  expect(find_by_id(panel_id, visible: :all).text(:all)).to include(help_text)
end

Alors('les étapes annoncées du formulaire sont :') do |table|
  expect(all('ol li').map { |item| item.text.strip }).to eq(table.raw.flatten)
end

Alors('le lien {string} s’ouvre dans une nouvelle fenêtre annoncée') do |text|
  link = find_link(text)

  expect(link[:target]).to eq('_blank')
  expect(link).to have_css('.fr-sr-only', text: 'nouvelle fenêtre', visible: :all)
end

Alors('le lien {string} a pour titre {string}') do |text, title|
  expect(find_link(text)[:title]).to eq(title)
end
