def identity_point_key(label)
  I18n.t('molecules.wallet_registry.identity_point_component.labels').key(label).to_s
end

Sachantque('les décisions du vérificateur du registre wallet sont ouvertes') do
  Setting.set(:wallet_registry_verifier_decisions_open, 'true')
end

After('@decisions_ouvertes') do
  Setting.invalidate_cache!
end

def registration_decision
  find_by_id('wallet-registration-decision', visible: :all)
end

Sachantque('tous les points d’identité de la demande au registre de {string} sont conformes') do |organization_name|
  authorization_request = wallet_registry_request_of(organization_name)
  verifier = FactoryBot.create(:user, :wallet_verifier)

  WalletRegistry::IdentityCheck::POINTS.each do |point|
    FactoryBot.create(:wallet_identity_check, authorization_request:, user: verifier, point:, result: 'conforming')
  end
end

Sachantque('tous les points d’identité de la demande au registre de {string} sont conformes sauf {string}') do |organization_name, label|
  authorization_request = wallet_registry_request_of(organization_name)
  verifier = FactoryBot.create(:user, :wallet_verifier)

  (WalletRegistry::IdentityCheck::POINTS - [identity_point_key(label)]).each do |point|
    FactoryBot.create(:wallet_identity_check, authorization_request:, user: verifier, point:, result: 'conforming')
  end
end

Quand('le point {string} de la demande au registre de {string} est classé non conforme par un autre vérificateur') do |label, organization_name|
  FactoryBot.create(
    :wallet_identity_check,
    authorization_request: wallet_registry_request_of(organization_name),
    user: FactoryBot.create(:user, :wallet_verifier),
    point: identity_point_key(label),
    result: 'non_conforming',
    reason: 'Site injoignable'
  )
end

Quand('je confirme l’inscription de l’organisation') do
  within('dialog#wallet-registration-modal', visible: :all) do
    click_button 'Inscrire l’organisation', visible: :all
  end
end

Alors('l’en-tête de la demande propose le bouton « Décider »') do
  within('#wallet-registry-request-header') { expect(page).to have_button('Décider') }
end

Quand('j’ouvre la fenêtre « Inscrire l’organisation »') do
  within(registration_decision) do
    click_on 'Décider'
    click_on 'Inscrire l’organisation'
  end
end

Quand('j’annule la fenêtre') do
  within('dialog#wallet-registration-modal') { click_on 'Annuler' }
end

Alors('le bouton « Inscrire l’organisation » est désactivé') do
  expect(registration_decision).to have_button('Inscrire l’organisation', disabled: true, visible: :all)
end

Alors('le bouton « Inscrire l’organisation » est actif') do
  within(registration_decision) do
    click_on 'Décider'
    expect(page).to have_button('Inscrire l’organisation', disabled: false)
  end
end

Alors('la décision indique {string}') do |text|
  expect(registration_decision.text(:all).squish).to include(text)
end

Alors('la fenêtre « Inscrire l’organisation au registre ? » est ouverte et a le focus') do
  dialog = find('dialog#wallet-registration-modal[open]', text: 'Inscrire l’organisation au registre ?')

  expect(page.evaluate_script("document.getElementById('wallet-registration-modal').contains(document.activeElement)")).to be(true)
  expect(dialog[:role]).to eq('alertdialog')
end

Alors('le focus est sur le bouton « Inscrire l’organisation »') do
  expect(page).to have_no_css('dialog#wallet-registration-modal[open]')
  expect(page.evaluate_script('document.activeElement.textContent').strip).to eq('Inscrire l’organisation')
  expect(page.evaluate_script("document.activeElement.getAttribute('aria-controls')")).to eq('wallet-registration-modal')
end

Alors('la demande au registre de {string} est toujours en cours de vérification') do |organization_name|
  expect(wallet_registry_request_of(organization_name).reload.state).to eq('submitted')
end

Alors('l’annonce des décisions fermées est sous l’en-tête de la demande, sur toute la largeur') do
  header = find_by_id('wallet-registry-request-header')

  expect(header).to have_css('.authorization-request-form-header__badges ~ div #wallet-registration-decision', text: 'Les décisions du vérificateur ne sont pas encore ouvertes')
  expect(header).to have_no_css('.fr-grid-row #wallet-registration-decision')
end
