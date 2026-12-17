RSpec.describe 'Wallet registry, step « Les contacts »' do
  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:user) { create(:user, given_name: 'Camille', family_name: 'Martin', email: 'camille.martin@clamart.fr').tap { |applicant| applicant.add_to_organization(organization, current: true) } }
  let(:authorization_request) do
    create(:authorization_request, :registre_wallet, applicant: user, organization:, fill_all_attributes: true).tap do |request|
      request.update!(contacts.transform_values { nil })
    end
  end
  let(:step_path) { authorization_request_form_build_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, id: 'contacts-de-l-organisation') }
  let(:param_key) { authorization_request.model_name.param_key }
  let(:contact_attributes) { %w[family_name given_name email phone_number] }
  let(:contacts) do
    {
      responsable_application: %w[Martin Camille camille.martin@clamart.fr 0472000000],
      contact_technique: ['Lefèvre', 'Jules', 'jules.lefevre@clamart.fr', '+33 (0)4 72 00 00 01'],
      delegue_protection_donnees: %w[Durand Alex dpo@clamart.fr 04.72.00.00.02],
    }.each_with_object({}) do |(type, values), attributes|
      contact_attributes.zip(values).each { |attribute, value| attributes[:"#{type}_#{attribute}"] = value }
    end
  end

  before { sign_in(user) }

  def click(button, fields)
    patch step_path, params: { button => '', param_key => fields }
  end

  def its_me_buttons
    response.parsed_body.css('[data-fill-contact-data-with-applicant-data-target="button"]')
  end

  describe 'GET the step' do
    before { get step_path }

    it 'asks for the three contacts and says they are not published (RG5, CA4)' do
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Étape 4/4', 'Qui pouvons-nous contacter dans votre organisation ?', 'Elles ne sont pas publiées')
      expect(response.body).to include('Responsable de l’application', 'Contact technique', 'Délégué à la protection des données (DPO)')
      expect(response.body).not_to match(/contact registre|suppression des données/i)
    end

    it 'labels the DPO phone as optional, without the required marker (RG1)' do
      phone = response.parsed_body.at_css("##{param_key}_delegue_protection_donnees_phone_number")

      expect([phone['required'], phone.ancestors('.fr-input-group').first.at_css('label').text.squish]).to eq([nil, 'Téléphone (facultatif)'])
    end

    it 'groups each contact in a titled fieldset (CA5)' do
      expect(response.body).to include('aria-labelledby="wallet-contact-contact_technique-title"', 'aria-describedby="wallet-contact-contact_technique-info"')
    end

    it 'fills no contact and leaves the three « C’est moi » hidden until the controller shows them (RG7)' do
      expect(its_me_buttons.size).to eq(3)
      expect(its_me_buttons.all? { |button| button['class'].split.include?('fr-hidden') }).to be true
      expect(response.body).not_to include('value="camille.martin@clamart.fr"')
    end
  end

  describe 'clicking « Suivant » on an empty step' do
    before { click(:next, contacts.transform_values { '' }) }

    it 'stays on the step with the eleven points to fix, the DPO phone being optional (CA3, RG1)' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('11 points à corriger avant de continuer', "href=\"##{param_key}_responsable_application_family_name\"", 'Indiquez le téléphone du contact technique.')
      expect(response.body).not_to include("href=\"##{param_key}_delegue_protection_donnees_phone_number\"")
      expect(response.parsed_body.at_css("##{param_key}_responsable_application_family_name-messages").text.squish).to eq('Indiquez le nom du responsable de l’application.')
    end
  end

  describe 'clicking « Suivant » with a badly formatted email and phone number (CA3)' do
    before { click(:next, contacts.merge(contact_technique_email: 'jules.lefevre@', delegue_protection_donnees_phone_number: '04 72')) }

    it 'names the contact in the summary and explains the format under the field' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('Contact technique : adresse électronique non valide', 'Délégué à la protection des données (DPO) : numéro de téléphone non valide')
      expect(response.body).to include('Indiquez une adresse électronique valide, par exemple nom@domaine.fr', 'Indiquez un numéro de téléphone valide, par exemple 04 72 00 00 00')
      expect(response.body).to include("#{param_key}_contact_technique_email-messages")
    end

    it 'does not put the field label before the message under the field (RG6)' do
      messages = %w[contact_technique_email delegue_protection_donnees_phone_number].map { |field| response.parsed_body.at_css("##{param_key}_#{field}-messages").text.squish }

      expect(messages).to eq(['Indiquez une adresse électronique valide, par exemple nom@domaine.fr', 'Indiquez un numéro de téléphone valide, par exemple 04 72 00 00 00'])
    end
  end

  describe 'clicking « Suivant » without the DPO phone (CA8)' do
    before { click(:next, contacts.merge(delegue_protection_donnees_phone_number: '')) }

    it 'goes to the next step' do
      expect(response).to have_http_status(:redirect)
    end
  end

  describe 'clicking « Enregistrer » with an incomplete step (RG8)' do
    before { click(:save, contact_technique_family_name: 'Lefèvre') }

    it 'keeps what was typed in the draft' do
      expect(authorization_request.reload.contact_technique_family_name).to eq('Lefèvre')
    end
  end

  describe 'clicking « Suivant » with the contacts filled but the step « Le service » emptied since (RG8)' do
    before do
      authorization_request.update!(wallet_service_description: '')
      click(:next, contacts)
    end

    it 'sends the applicant back to the step « Le service » and shows its errors only' do
      expect(response).to redirect_to(authorization_request_form_build_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, id: 'service'))

      follow_redirect!
      expect(response.body).to include('Étape 2/4', 'Un point à corriger avant de continuer', "href=\"##{param_key}_wallet_service_description\"")
      expect(response.body).not_to include('Indiquez le nom du responsable de l’application.')
    end

    it 'resumes the request on the step « Le service »' do
      get authorization_request_form_path(form_uid: 'registre-wallet', id: authorization_request.id)

      expect(response).to redirect_to(authorization_request_form_build_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, id: 'service'))
    end

    it 'shows no error when the applicant comes back to the step later' do
      follow_redirect!
      get response.request.path

      expect(response.body).not_to include('point à corriger')
    end
  end

  describe 'reopening a completed draft whose step « Le service » was emptied since (RG8)' do
    let(:form_path) { authorization_request_form_path(form_uid: 'registre-wallet', id: authorization_request.id) }

    before do
      click(:next, contacts)
      authorization_request.update!(wallet_service_description: '')
      get form_path
    end

    it 'resumes the request on the step « Le service » with its errors' do
      expect(response).to redirect_to(authorization_request_form_build_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, id: 'service'))

      follow_redirect!
      expect(response.body).to include('Étape 2/4', 'Un point à corriger avant de continuer', "href=\"##{param_key}_wallet_service_description\"")
    end
  end

  describe 'reopening a draft left on a step not filled yet' do
    before do
      cookies["demande_#{authorization_request.id}_build_step"] = 'contacts-de-l-organisation'
      get authorization_request_form_path(form_uid: 'registre-wallet', id: authorization_request.id)
    end

    it 'resumes the request where the applicant left it, without errors' do
      expect(response).to redirect_to(step_path)
    end
  end

  describe 'clicking « Suivant » with the three contacts filled (CA1)' do
    before { click(:next, contacts) }

    it 'saves them in the draft and shows them in the summary' do
      expect(response).to have_http_status(:redirect)
      expect(authorization_request.reload.data.slice(*contacts.keys.map(&:to_s)).values).to eq(contacts.values)

      follow_redirect! while response.redirect?
      expect(response.body).to include('Les contacts de l’organisation', 'Ces contacts ne sont pas publiés.', 'Jules Lefèvre', 'dpo@clamart.fr')
    end
  end
end
