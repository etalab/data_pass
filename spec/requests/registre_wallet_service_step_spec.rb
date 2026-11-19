RSpec.describe 'Wallet registry, step « Le service »' do
  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:user) { create(:user).tap { |applicant| applicant.add_to_organization(organization, current: true) } }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user, organization:, **organization_step) }
  let(:organization_step) do
    {
      wallet_privacy_policy_url: 'https://www.clamart.fr/confidentialite',
      wallet_support_email: 'contact@clamart.fr',
      wallet_not_registered_elsewhere: true,
    }
  end
  let(:step_path) { authorization_request_form_build_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, id: 'service') }
  let(:param_key) { authorization_request.model_name.param_key }
  let(:service) do
    {
      wallet_service_name: 'Vélocité Libre-service',
      wallet_service_identifier: 'libre-service',
      wallet_service_description: 'Location de vélos en libre-service dans la métropole de Lyon.',
      wallet_service_name_proof: [Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/dummy.pdf'), 'application/pdf')],
    }
  end

  before { sign_in(user) }

  def click_next(fields)
    patch step_path, params: { next: '', param_key => fields }
  end

  describe 'GET the step' do
    before { get step_path }

    it 'shows the three fields, the counter and the read-only entitlement' do
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Étape 2/4', 'Quel service demandera des données au wallet ?', '0/50 caractères')
      expect(response.body).to include("#{param_key}_wallet_service_name", "#{param_key}_wallet_service_identifier", "#{param_key}_wallet_service_description")
      expect(response.body).to include('Habilitation du service', 'Fournisseur de services (Service_Provider)', 'aria-labelledby="wallet-service-card-title"')
    end

    it 'hides the wallet preview from screen readers, since it repeats the name' do
      expect(response.body).to include('<div class="wx-wallet" aria-hidden="true">')
    end

    it 'shows « ? » in the preview avatar while the service has no name' do
      expect(response.body).to include('<span class="wx-avatar" data-wallet-service-target="previewInitial">?</span>')
    end

    it 'offers no field for the entitlement' do
      expect(response.body).not_to include('wallet_entitlement')
    end
  end

  describe 'clicking « Suivant » on an empty step' do
    before { click_next(wallet_service_name: '') }

    it 'stays on the step with the three points to fix' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('3 points à corriger avant de continuer', "href=\"##{param_key}_wallet_service_name\"")
    end

    it 'tells in the error summary what each empty field needs' do
      expect(response.body).to include('Nom du service : indiquez un nom', 'Identifiant du service : indiquez un identifiant', 'Description du service : décrivez le service')
    end

    it 'keeps the step and the request in the page title' do
      expect(response.body).to include("<title>Le service - Registre des parties utilisatrices du wallet - #{authorization_request.name} - DataPass</title>")
    end
  end

  describe 'clicking « Suivant » with a name absent from Sirene and no proof' do
    before { click_next(service.except(:wallet_service_name_proof)) }

    it 'asks for the proof and tells which files it accepts' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('Justificatif du nom du service', 'PDF, PNG ou JPEG, 10 Mo au plus.')
    end
  end

  describe 'the name proof field' do
    let(:proof_input) { response.parsed_body.at_css("input##{param_key}_wallet_service_name_proof") }

    context 'when no proof is attached yet' do
      before do
        authorization_request.update!(wallet_service_name: 'Vélocité Libre-service')
        get step_path
      end

      it 'takes a single required file, like the prototype' do
        expect(proof_input['multiple']).to be_nil
        expect(proof_input['aria-required']).to eq('true')
        expect(proof_input['name']).to eq("#{param_key}[wallet_service_name_proof][]")
      end
    end

    context 'when a proof is already attached' do
      before do
        authorization_request.update!(service)
        get step_path
      end

      it 'names the attached file in plain text, without a link nor a delete button' do
        expect(response.body).to include('Fichier joint : dummy.pdf')
        expect(response.body).not_to include('Supprimer ce fichier', 'rails/active_storage')
        expect(proof_input['aria-required']).to eq('false')
      end
    end
  end

  describe 'clicking « Suivant » with a proof already attached' do
    before { authorization_request.update!(service) }

    it 'keeps the attached proof when no other file is chosen' do
      click_next(service.except(:wallet_service_name_proof))

      expect(response).to have_http_status(:redirect)
      expect(authorization_request.reload.wallet_service_name_proof.map { |file| file.filename.to_s }).to eq(['dummy.pdf'])
    end

    it 'replaces the attached proof with the new file' do
      click_next(service.merge(wallet_service_name_proof: [Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/another_dummy.pdf'), 'application/pdf')]))

      expect(response).to have_http_status(:redirect)
      expect(authorization_request.reload.wallet_service_name_proof.map { |file| file.filename.to_s }).to eq(['another_dummy.pdf'])
    end
  end

  describe 'clicking « Suivant » with a new proof while another field is in error (RG7)' do
    let(:kept_proof) { response.parsed_body.at_css("input[type=hidden][name='#{param_key}[wallet_service_name_proof][]']") }

    before { click_next(service.merge(wallet_service_description: '')) }

    it 'shows the chosen file as attached' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body.text.squish).to include('Fichier joint : dummy.pdf')
      expect(response.parsed_body.at_css("input##{param_key}_wallet_service_name_proof")['aria-required']).to eq('false')
    end

    it 'keeps the file attached once the error is corrected, without choosing it again' do
      click_next(service.except(:wallet_service_name_proof).merge(wallet_service_name_proof: [kept_proof['value']]))

      expect(response).to have_http_status(:redirect)
      expect(authorization_request.reload.wallet_service_name_proof.map { |file| file.filename.to_s }).to eq(['dummy.pdf'])
    end
  end

  describe 'clicking « Suivant » with a file of the wrong type while another field is in error' do
    let(:refused_file) { Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/api_impot_particulier_v1_attributes.json'), 'application/json') }

    def click_next_with_refused_file
      click_next(service.merge(wallet_service_description: '', wallet_service_name_proof: [refused_file]))
    end

    it 'does not store the refused file' do
      expect { click_next_with_refused_file }.not_to change(ActiveStorage::Blob, :count)
    end

    context 'when the step is shown again' do
      before { click_next_with_refused_file }

      it 'says the type is refused under the field' do
        expect(response.parsed_body.at_css("##{param_key}_wallet_service_name_proof-messages")).to be_present
      end

      it 'does not keep the refused file' do
        expect(response.parsed_body.text.squish).not_to include('Fichier joint : api_impot_particulier_v1_attributes.json')
        expect(response.parsed_body.at_css("input[type=hidden][name='#{param_key}[wallet_service_name_proof][]']")).to be_nil
      end
    end
  end

  describe 'clicking « Suivant » with a name of 51 characters (CA2)' do
    before { click_next(service.merge(wallet_service_name: 'V' * 51)) }

    it 'stays on the step, the counter is in error and a message asks to shorten it' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('51/50 caractères', 'wx-count is-over', 'Le nom du service compte 51 caractères. Raccourcissez-le à 50 caractères au plus')
    end

    it 'counts the characters in the error summary' do
      expect(response.body).to include('Nom du service : 51 caractères, le maximum est 50')
    end

    it 'does not put the field label before the message under the field (RG6)' do
      expect(response.parsed_body.at_css("##{param_key}_wallet_service_name-messages").text.squish).to start_with('Le nom du service compte 51 caractères')
    end
  end

  describe 'clicking « Suivant » with a badly formatted identifier' do
    before { click_next(service.merge(wallet_service_identifier: 'Libre_Service')) }

    it 'names the field in the error summary' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('Identifiant du service : corrigez le format, par exemple libre-service-lyon')
    end
  end

  describe 'clicking « Suivant » with the description « test » (CA4)' do
    before { click_next(service.merge(wallet_service_description: 'test')) }

    it 'stays on the step with a message linked to the field' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('Description du service : 15 caractères au moins, avec des mots', "href=\"##{param_key}_wallet_service_description\"")
    end

    it 'asks under the field for one or two sentences of 15 characters at least' do
      field_message = response.parsed_body.at_css("##{param_key}_wallet_service_description-messages")

      expect(field_message.text.squish).to eq('Décrivez le service en une ou deux phrases, 15 caractères au moins.')
    end
  end

  describe 'identifier already used by another service of the organization' do
    let(:other_applicant) { create(:user).tap { |applicant| applicant.add_to_organization(organization, current: true) } }

    before do
      create(:authorization_request, :registre_wallet, state_trait, organization:, applicant: other_applicant, wallet_service_identifier: 'libre-service')
      click_next(service)
    end

    context 'when that request is being verified (CA3)' do
      let(:state_trait) { :submitted }

      it 'stays on the step with a message linked to the field' do
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('Un service d’un établissement de votre organisation utilise déjà cet identifiant. Ajoutez un mot pour le distinguer, par exemple libre-service-velo.', "href=\"##{param_key}_wallet_service_identifier\"")
      end
    end

    context 'when that request is a draft of another person (CA9)' do
      let(:state_trait) { :draft }

      it 'goes on to the summary' do
        expect(response).to have_http_status(:redirect)
        expect(authorization_request.reload.wallet_service_identifier).to eq('libre-service')
      end
    end
  end

  describe 'GET the summary' do
    let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user, organization:, fill_all_attributes: true, **organization_step) }

    before do
      authorization_request.update!(service)
      get summary_authorization_request_form_path(form_uid: 'registre-wallet', id: authorization_request.id)
    end

    it 'shows the service name as a title, then its identifier, description and name proof' do
      expect(response.body).to include('<h3 class="contact-card__full_name fr-mb-2w">Vélocité Libre-service</h3>')
      expect(response.body).to include('Identifiant', 'Description', 'Justificatif du nom')
      expect(response.parsed_body.text.squish).to include('dummy.pdf (non publié)')
      expect(response.parsed_body.at_css('a[href*="/rails/active_storage/"]').text).to eq('dummy.pdf')
      expect(response.body).not_to include('Wallet service', 'Habilitation du service')
    end
  end

  describe 'clicking « Suivant » with the three fields filled (CA1)' do
    before { click_next(service) }

    it 'saves the service in the draft' do
      expect(response).to have_http_status(:redirect)
      expect(authorization_request.reload.data.slice('wallet_service_name', 'wallet_service_identifier', 'wallet_service_description').values).to eq(service.except(:wallet_service_name_proof).values)
      expect(authorization_request.wallet_service_name_proof.first.filename.to_s).to eq('dummy.pdf')
    end
  end
end
