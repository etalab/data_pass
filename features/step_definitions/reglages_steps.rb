Sachantque('le réglage {string} vaut {string} en base de données') do |key, value|
  Setting.set(key, value)
end

Quand('je clique sur {string} pour le réglage {string}') do |link, name|
  within('tbody tr', text: name) do
    click_link_or_button link
  end
end

Alors('le réglage {string} affiche {string}') do |name, text|
  within('tbody tr', text: name) do
    expect(page).to have_text(text)
  end
end

Alors('le réglage {string} n’affiche pas {string}') do |name, text|
  within('tbody tr', text: name) do
    expect(page).to have_no_text(text)
  end
end

Alors('le réglage {string} ne propose pas {string}') do |name, link|
  within('tbody tr', text: name) do
    expect(page).to have_no_link(link)
  end
end
