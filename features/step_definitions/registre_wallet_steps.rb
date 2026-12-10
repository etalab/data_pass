Quand('je me rends sur la page de démarrage du registre wallet') do
  visit authorization_request_form_introduction_path(form_uid: 'registre-wallet')
end

Sachantque('le répertoire Sirene n’a pas encore renseigné mon organisation') do
  current_user!.current_organization.update!(insee_payload: nil)
end

Quand('je me rends sur la page de démarrage du registre wallet en répondant {string}') do |answer|
  parcours = { 'le dirigeant d’une entreprise' => 'dirigeant', 'un agent public' => 'agent' }.fetch(answer)

  visit new_authorization_request_path(definition_id: 'registre-wallet', eligibility_confirmed: true, parcours:)
end

Quand('je me rends sur l’arbre d’éligibilité du registre wallet') do
  visit new_authorization_request_path(definition_id: 'registre-wallet')
end

Quand('le répertoire Sirene renseigne mon organisation') do
  organization = current_user!.current_organization

  stub_request(:get, %r{^https://api.insee.fr/api-sirene/prive/3.11/siret/#{organization.siret}}).to_return(status: 200, headers: { 'Content-Type' => 'application/json' }, body: Rails.root.join("spec/fixtures/insee/#{organization.siret}.json").read)
  UpdateOrganizationINSEEPayloadJob.perform_now(organization.id, force: true)
end

Quand('le répertoire Sirene ne répond plus') do
  stub_request(:get, %r{^https://api.insee.fr/api-sirene/prive/3.11/siret/}).to_return(status: 503)
end

Quand('le répertoire Sirene répond de nouveau') do
  siret = current_user!.current_organization.siret

  stub_request(:get, %r{^https://api.insee.fr/api-sirene/prive/3.11/siret/#{siret}}).to_return(status: 200, headers: { 'Content-Type' => 'application/json' }, body: Rails.root.join("spec/fixtures/insee/#{siret}.json").read)
end

Alors('aucun élément ne passe sous la barre « Précédent \\/ Suivant » quand je parcours l’étape au clavier dans une fenêtre basse') do
  page.current_window.resize_to(1280, 600)
  page.execute_script('document.activeElement.blur(); window.scrollTo(0, 0)')

  hidden_elements = Array.new(35) do
    page.driver.browser.keyboard.type(:Tab)
    page.evaluate_script(<<~JS)
      (() => {
        const element = document.activeElement
        const bar = document.querySelector('.sticky-bar')
        if (!element || element === document.body || !bar || bar.contains(element)) return null
        const box = element.getBoundingClientRect()
        const barBox = bar.getBoundingClientRect()
        return box.bottom > barBox.top && box.top < barBox.bottom ? element.id || element.textContent.trim() : null
      })()
    JS
  end

  expect(hidden_elements.compact).to be_empty
end

def login_as_applicant_of_wallet_organization(siret)
  @current_user_email = 'demandeur@gouv.fr'
  user = User.find_by(email: @current_user_email) || FactoryBot.create(:user, email: @current_user_email)
  organization = Organization.find_by(legal_entity_id: siret) || FactoryBot.create(:organization, siret:)

  add_current_organization_to_user(user, organization)
  user.save!

  mock_identity_federators(user)
end

def login_as_certified_executive_of_wallet_organization(siret)
  login_as_applicant_of_wallet_organization(siret)
  mock_proconnect_dirigeant(User.find_by(email: @current_user_email))
  @wallet_registry_certified_executive = true
end

Sachantque("je suis un demandeur d'une entreprise") do
  login_as_certified_executive_of_wallet_organization('32816124500027')
end

Sachantque("je suis un demandeur d'un établissement non diffusible") do
  login_as_certified_executive_of_wallet_organization('12345678900015')
end

Sachantque("je suis un demandeur d'un établissement non diffusible dont Sirene donne l’adresse") do
  login_as_certified_executive_of_wallet_organization('12345678900023')
end

Sachantque('j’ai un brouillon du registre wallet dont l’identité n’a pas pu être récupérée') do
  user = current_user!

  user.current_organization.update!(insee_payload: nil, insee_consecutive_failures: 1)
  FactoryBot.create(:authorization_request, :registre_wallet, applicant: user, organization: user.current_organization)
end

Quand('ma certification de dirigeant est retirée') do
  current_user!.organizations_users.find_each { |organizations_user| organizations_user.update!(dirigeant_verified_at: nil) }
end

Quand('je reprends mon brouillon du registre wallet') do
  visit authorization_request_form_path(form_uid: 'registre-wallet', id: AuthorizationRequest::RegistreWallet.last.id)
end

Quand('je démarre une demande au registre wallet') do
  if @wallet_registry_certified_executive
    step 'je me rends sur la page de démarrage du registre wallet en répondant "le dirigeant d’une entreprise"'
    click_on 'S’identifier avec ProConnect'
  else
    visit authorization_request_form_introduction_path(form_uid: 'registre-wallet')
  end
  click_on 'Débuter ma demande'
end

Quand('je remplis ce que le registre publie') do
  fill_in 'Adresse de votre politique de confidentialité', with: 'https://www.clamart.fr/confidentialite'
  fill_in 'Adresse électronique', with: 'contact@clamart.fr'
end

def wait_for_stimulus_controller(identifier)
  connected_script = "Boolean(window.Stimulus?.getControllerForElementAndIdentifier(document.querySelector('[data-controller~=#{identifier}]'), '#{identifier}'))"

  page.document.synchronize do
    raise Capybara::ExpectationNotMet, "#{identifier} controller not connected" unless page.evaluate_script(connected_script)
  end
end

Quand('je quitte le champ {string}') do |label|
  wait_for_stimulus_controller('field-format')
  find_field(label).send_keys(:tab)
end

def error_messages_under_field(label)
  field = find_field(label)

  field.find(:xpath, 'ancestor::div[contains(@class, "fr-input-group")][1]').all('.fr-message--error').map(&:text)
end

Alors('le champ {string} n’a plus de message d’erreur') do |label|
  expect(page).to have_no_css("##{find_field(label)[:id]}-messages")
  expect(error_messages_under_field(label)).to be_empty
end

Alors('le champ {string} a pour message d’erreur {string}') do |label, message|
  expect(error_messages_under_field(label).join(' ')).to include(message)
end

Alors('le lecteur d’écran annonce {string}') do |text|
  expect(page).to have_css('[role="status"]#wallet-field-format-announcer', text:, visible: :all)
end

Quand('je tape au clavier {string} dans le champ {string}') do |value, label|
  wait_for_stimulus_controller('wallet-service')
  find_field(label).send_keys(value)
end

Quand('j’efface au clavier le champ {string} puis tape {string}') do |label, value|
  wait_for_stimulus_controller('wallet-service')
  field = find_field(label)
  field.send_keys(*Array.new(field.value.length, :backspace), value)
end

Quand('je remplis {string} avec {string}, je quitte le champ et le brouillon s’enregistre') do |label, value|
  wait_for_stimulus_controller('autosave')
  previous_saved_at = find_by_id('wallet-saved-at')['data-saved-at']
  fill_in label, with: value
  find_field(label).send_keys(:tab)
  expect(page).to have_css('#wallet-saved-at') { |saved_at| saved_at['data-saved-at'] != previous_saved_at }
end

Alors('le brouillon du registre wallet est archivé') do
  expect(AuthorizationRequest::RegistreWallet.last).to be_archived
end

Alors("le brouillon du registre wallet n'est pas archivé") do
  expect(AuthorizationRequest::RegistreWallet.last).not_to be_archived
end

Alors('le brouillon du registre wallet a pour site {string}') do |url|
  expect(AuthorizationRequest::RegistreWallet.last.reload.wallet_website_url.to_s).to eq(url)
end

Quand('l’INSEE renomme l’organisation en {string}') do |name|
  organization = AuthorizationRequest::RegistreWallet.last.organization
  renamed_payload = organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'denominationUniteLegale' => name } })

  organization.update!(insee_payload: renamed_payload)
  stub_request(:get, %r{^https://api.insee.fr/api-sirene/prive/3.11/siret/#{organization.siret}}).to_return(status: 200, headers: { 'Content-Type' => 'application/json' }, body: { 'etablissement' => renamed_payload['etablissement'] }.to_json)
end

Quand('je recharge la page') do
  visit current_url
end

Quand('ma demande du registre wallet ne peut plus être modifiée') do
  AuthorizationRequest::RegistreWallet.last.archive!
end

WALLET_REQUEST_STATES = {
  'en cours de vérification' => :submitted,
  'en brouillon' => :draft,
}.freeze

Sachantque('un autre service de mon organisation, {string}, utilise l’identifiant {string}') do |state, identifier|
  organization = current_user!.current_organization
  other_applicant = FactoryBot.create(:user)
  add_current_organization_to_user(other_applicant, organization)
  other_applicant.save!

  FactoryBot.create(:authorization_request, :registre_wallet, WALLET_REQUEST_STATES.fetch(state), organization:, applicant: other_applicant, wallet_service_identifier: identifier)
end

Quand('je remplis l’étape « L’organisation » du registre wallet') do
  steps %(
    Quand je remplis ce que le registre publie
    Et je coche "n’est enregistrée comme partie utilisatrice dans aucun autre État de l’Union"
    Et je clique sur "Suivant"
    Alors la page contient "Quel service demandera des données au wallet ?"
  )
end

def fill_in_without_typing(label, with:)
  return fill_in(label, with:) unless javascript?

  page.execute_script('window._cuprite.set(arguments[0], arguments[1])', find_field(label), with)
end

Quand('je saisis {string} dans {string}') do |value, label|
  fill_in_without_typing label, with: value
end

Quand('je décris le service {string} avec l’identifiant {string} sans justificatif') do |name, identifier|
  fill_in_without_typing 'Nom du service', with: name
  fill_in_without_typing 'Identifiant du service', with: identifier
  fill_in_without_typing 'Description du service', with: 'Location de vélos en libre-service dans la métropole de Lyon.'
end

Quand('je décris le service {string} avec l’identifiant {string}') do |name, identifier|
  steps %(Quand je décris le service "#{name}" avec l’identifiant "#{identifier}" sans justificatif)
  find_field('authorization_request_registre_wallet_wallet_service_name_proof', visible: :all).set(Rails.root.join('spec/fixtures/dummy.pdf').to_s)
end
