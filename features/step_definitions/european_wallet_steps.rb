Sachantque('le registre du portefeuille européen est ouvert') do
  Setting.set(:european_wallet_registry_open, 'true')
end

After('@registre_ouvert') do
  Setting.invalidate_cache!
end

Alors('le fil d’Ariane mène de « {} » à « {} »') do |home, current|
  within('.fr-breadcrumb') do
    expect(page).to have_link(home, href: '/')
    expect(page).to have_css('[aria-current]', text: current)
  end
end

Alors('l’entrée du menu « {} » est la page courante') do |label|
  expect(page).to have_css('.fr-nav__link[aria-current="page"]', text: label)
end

Alors('les sections de la page se suivent dans cet ordre :') do |table|
  titles = page.all('#content h1, #content h2').map(&:text)

  expect(titles).to eq(table.raw.flatten)
end

Alors('la page ne contient pas de lien {string}') do |label|
  expect(page).to have_no_link(label)
end

Alors("l'en-tête contient un lien {string} vers {string}") do |label, href|
  within('#header') do
    expect(page).to have_link(label, href:)
  end
end

Alors('l’encart de l’accueil mène à {string}') do |href|
  within('#portefeuille-europeen') do
    expect(page).to have_link('Découvrir le registre du portefeuille européen', href:)
  end
end

Alors('l’onglet « Organisations » contient une mise en avant {string}') do |text|
  within('#tab-organisations-panel') do
    expect(page).to have_css('.fr-callout', text:)
  end
end

Alors('la section des acteurs contient {string}') do |text|
  within('#acteurs') do
    expect(page).to have_text(text)
  end
end

Alors('la section des acteurs ne contient pas {string}') do |text|
  within('#acteurs') do
    expect(page).to have_no_text(text)
  end
end

Alors('l’onglet « {} » est sélectionné') do |label|
  expect(page).to have_css('.fr-tabs__tab[aria-selected="true"]', text: label)
end

Alors('l’exemple de fiche publique « {} » présente dans l’ordre :') do |name, table|
  within('#tab-organisations-panel .lp-entry') do
    expect(page).to have_css('.lp-entry__name', exact_text: name)

    lines = page.all('dl dt').map(&:text).zip(page.all('dl dd').map(&:text))

    expect(lines).to eq(table.raw)
  end
end

Alors('l’exemple de fiche publique déclare « {} » puis « {} »') do |first_use, second_use|
  within('#tab-organisations-panel .lp-entry') do
    expect(page.all('.lp-entry__use strong').map(&:text)).to eq([first_use, second_use])
  end
end

Alors('{int} liens « {} » mènent au bloc de la lettre d’information') do |count, label|
  expect(page).to have_link(label, exact: true, href: '#etre-prevenu', count:)
end

Alors('{int} liens « {} » mènent à {string}') do |count, label, href|
  expect(page).to have_link(label, exact: true, href:, count:)
end
