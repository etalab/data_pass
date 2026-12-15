RSpec.describe 'Wallet registry, summary and submission' do
  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:user) { create(:user, given_name: 'Camille', family_name: 'Martin', email: 'camille.martin@clamart.fr').tap { |applicant| applicant.add_to_organization(organization, current: true) } }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :draft, applicant: user, organization:, fill_all_attributes: true) }
  let(:summary_path) { summary_authorization_request_form_path(form_uid: 'registre-wallet', id: authorization_request.id) }
  let(:submit_path) { authorization_request_form_path(form_uid: 'registre-wallet', id: authorization_request.id) }
  let(:param_key) { authorization_request.model_name.param_key }
  let(:both_consents) { { wallet_registration_policy_accepted: '1', wallet_information_certified: '1' } }
  let(:page) { response.parsed_body }

  before { sign_in(user) }

  def submit(consents)
    patch submit_path, params: { submit: '', param_key => consents }
  end

  describe 'while the official identity of the organization is not retrieved, Sirene being down (RG9, CA12)' do
    let(:awaited_message) { 'Les informations officielles de votre organisation n’ont pas encore pu être récupérées. DataPass réessaie automatiquement : vous pourrez soumettre votre demande dès qu’elles seront disponibles. Votre brouillon est conservé.' }

    before { authorization_request.organization.update!(insee_payload: nil, insee_consecutive_failures: 1, last_insee_payload_updated_at: 1.hour.ago) }

    it 'says so at the top of the summary' do
      get summary_path

      expect(page.at_css('#wallet-identity-awaited').text.squish).to eq(awaited_message)
    end

    it 'refuses the submission, keeps the message and lists no step to correct' do
      submit(both_consents)

      expect(response).to have_http_status(:unprocessable_content)
      expect(authorization_request.reload).to be_draft
      expect(page.at_css('#wallet-identity-awaited[autofocus]').text.squish).to eq(awaited_message)
      expect(page.at_css('#wallet-incomplete-steps')).to be_nil
    end

    it 'lets the submission go once DataPass retrieves the identity' do
      authorization_request.organization.update!(insee_payload: build(:organization, siret: '21920023500014').insee_payload, insee_consecutive_failures: 0, last_insee_payload_updated_at: Time.current)

      submit(both_consents)

      expect(authorization_request.reload).to be_submitted
    end
  end

  describe 'GET the summary' do
    before { get summary_path }

    it 'asks to check the request before submitting it, within the registry delay (R1)' do
      expect(page.at_css('h2').text).to eq('Vérifiez votre demande avant de la soumettre')
      expect(response.body).to include('Le registre vérifie ensuite votre organisation dans les meilleurs délais.')
      expect(page.css('.fr-alert--warning')).to be_empty
    end

    it 'does not repeat the heading in the generic summary notice' do
      expect(page.css('.fr-notice')).to be_empty
      expect(response.body).not_to include('Vérifiez le récapitulatif de votre demande')
    end

    it 'shows neither the generic applicant and organization banner nor the draft save time (R2, R9)' do
      expect(response.body).not_to include('Ces informations ne sont pas modifiables', 'Brouillon enregistré')
    end

    it 'gives the entitlement of the service under its description (RG1)' do
      service_block = page.at_css("##{ActionView::RecordIdentifier.dom_id(authorization_request, :wallet_service)}").text.squish

      expect(service_block).to match(/Description.+HabilitationFournisseur de services \(Service_Provider\)/)
    end

    it 'opens the contacts with the applicant (R3)' do
      cards = page.css("##{ActionView::RecordIdentifier.dom_id(authorization_request, :wallet_contacts)} .contact-card__kind").map(&:text)

      expect(cards).to eq(['Demandeur', 'Responsable de l’application', 'Contact technique', 'Délégué à la protection des données (DPO)'])
      applicant_card = page.at_css("##{ActionView::RecordIdentifier.dom_id(authorization_request, :wallet_applicant)}").text.squish

      expect(applicant_card).to include("#{user.reload.given_name.capitalize} #{user.family_name.capitalize}", 'Agent de la commune, connecté par ProConnect', 'camille.martin@clamart.fr')
    end

    it 'names the registry submission and leaves the boxes to the server (R10, R11)' do
      expect(page.at_css('#submit_authorization_request').text).to eq('Soumettre la demande d’enregistrement')
      expect(page.at_css("form##{ActionView::RecordIdentifier.dom_id(authorization_request)}")['novalidate']).to be_present
    end
  end

  describe 'submit without the two boxes' do
    before { submit(wallet_registration_policy_accepted: '1', wallet_information_certified: '0') }

    it 'keeps the draft and asks to check both boxes on the page (R11)' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(authorization_request.reload).to be_draft
      expect(page.at_css('#wallet-consents-messages').text).to include('Cochez les deux cases pour soumettre votre demande.')
      expect(page.css('#wallet-incomplete-steps')).to be_empty
    end

    it 'names the group of boxes, ties the message to it and focuses the unchecked box' do
      consents = page.at_css('fieldset#wallet-consents')

      expect(consents['aria-labelledby']).to eq('wallet-consents-legend wallet-consents-messages')
      expect(page.at_css('#wallet-consents-legend').text).to eq('Vos engagements')
      expect(page.css('#wallet-consents input[autofocus]').pluck('name')).to eq(["#{param_key}[wallet_information_certified]"])
    end

    it 'stays a summary, without the first step heading, the generic error summary nor the draft save time' do
      expect(page.at_css('h2').text).to eq('Vérifiez votre demande avant de la soumettre')
      expect(response.body).not_to include('Quelle organisation enregistrez-vous', 'Un point à corriger', 'Brouillon enregistré')
    end
  end

  describe 'submit with an incomplete step' do
    before do
      authorization_request.update_columns(data: authorization_request.data.merge('wallet_service_description' => '', 'wallet_technical_contact_email' => ''))
      submit(both_consents)
    end

    it 'links to each incomplete step, in order' do
      links = page.css('#wallet-incomplete-steps a').map(&:text)

      expect(response).to have_http_status(:unprocessable_content)
      expect(links).to eq(['Corriger l’étape 2 : le service', 'Corriger l’étape 4 : les contacts'])
    end

    it 'focuses the list of steps rather than the boxes' do
      expect(page.css('[autofocus]').pluck('id')).to eq(['wallet-incomplete-steps'])
    end
  end

  describe 'submit while the public sector of the organization is still unknown' do
    before do
      organization.update!(insee_payload: organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'categorieJuridiqueUniteLegale' => nil } }))
      submit(both_consents)
    end

    it 'keeps the draft and asks to retrieve the organization again (4 ter)' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(authorization_request.reload).to be_draft
      expect(page.at_css('#wallet-incomplete-steps').text).to include('Corriger l’étape 1 : l’organisation', 'Relancez la récupération depuis l’étape « L’organisation »')
    end
  end

  describe 'submit once the organization is closed' do
    before do
      payload = authorization_request.organization.insee_payload.deep_dup
      payload['etablissement']['periodesEtablissement'].find { |period| period['dateFin'].nil? }['etatAdministratifEtablissement'] = 'F'
      authorization_request.organization.update!(insee_payload: payload)
      submit(both_consents)
    end

    it 'keeps the draft and says the organization cannot be registered (Q16)' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(authorization_request.reload).to be_draft
      expect(page.at_css('#wallet-incomplete-steps').text).to include('Corriger l’étape 1 : l’organisation', 'Votre organisation est fermée dans le répertoire Sirene')
    end
  end

  describe 'submit while the organization identity is still loading (RG9)' do
    before do
      authorization_request.organization.update!(insee_payload: nil)
      submit(both_consents)
    end

    it 'gives a single reason, at the top of the summary, and no step to correct' do
      expect(page.at_css('#wallet-identity-awaited')).to be_present
      expect(page.at_css('#wallet-incomplete-steps')).to be_nil
      expect(response.body).not_to include('Relancez la récupération')
    end
  end

  describe 'submit a complete request' do
    before { submit(both_consents) }

    it 'sends it to verification and tells what comes next (T1)' do
      expect(response).to redirect_to(dashboard_path)
      expect(authorization_request.reload).to be_submitted

      follow_redirect! while response.redirect?

      expect(response.body).to include("La demande d’enregistrement de #{authorization_request.wallet_service_name} a été soumise avec succès", 'Le registre la vérifie dans les meilleurs délais.')
    end

    it 'lists it among the requests being verified, never « instruites » (Z35)' do
      follow_redirect! while response.redirect?

      expect(response.body).to include('Demandes en cours de vérification')
      expect(response.body).not_to include('en cours d&#39;instruction', "en cours d'instruction")
    end
  end

  describe 'GET a submitted request' do
    before do
      authorization_request.update!(state: 'submitted')
      get summary_path
    end

    it 'shows it read only, without wizard step nor draft wording (T3)' do
      expect(response.body).not_to include('Étape 1/4', 'Brouillon enregistré', 'Vérifiez ses informations', 'Vérifiez votre demande avant de la soumettre')
      expect(page.css('#submit_authorization_request')).to be_empty
    end
  end
end
