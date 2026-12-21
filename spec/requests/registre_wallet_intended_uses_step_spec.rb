RSpec.describe 'Wallet registry, step « Les utilisations prévues »' do
  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:user) { create(:user).tap { |applicant| applicant.add_to_organization(organization, current: true) } }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user, organization:, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:pid) { WalletRegistry::Rulebook.available.find_by!(identifier: 'pid') }
  let(:mdl) { WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl') }
  let(:param_key) { authorization_request.model_name.param_key }
  let(:step_path) { authorization_request_form_build_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, id: 'utilisations-prevues') }
  let(:uses_path) { authorization_request_form_wallet_intended_uses_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id) }
  let(:use_path) { authorization_request_form_wallet_intended_use_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, id: use.id) }
  let(:rulebooks_path) { authorization_request_form_wallet_intended_use_rulebooks_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, intended_use_id: use.id) }

  before { sign_in(user) }

  def stored_uses
    WalletRegistry::IntendedUse.where(authorization_request_id: authorization_request.id).order(:id).to_a
  end

  def rulebook_params(claim_ids)
    requested_rulebook = use.active_requested_rulebooks.first

    { '0' => { 'id' => requested_rulebook.id.to_s, 'claim_ids' => claim_ids || ['', *requested_rulebook.claim_ids.map(&:to_s)] } }
  end

  def use_params(attributes = {}, claim_ids: nil)
    fields = { 'id' => use.id.to_s, 'name' => use.name, 'purpose' => use.purpose, 'start_date' => use.start_date.iso8601 }

    { '0' => fields.merge('requested_rulebooks_attributes' => rulebook_params(claim_ids)).merge(attributes) }
  end

  def form_params(uses_params = use_params)
    { param_key => { wallet_intended_uses_attributes: uses_params } }
  end

  def rulebook_path(rulebook)
    authorization_request_form_wallet_intended_use_rulebook_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, intended_use_id: use.id, id: rulebook.id)
  end

  describe 'GET the step with one use' do
    before { get step_path }

    it 'shows the use, its attestation with the checked data, and no preview selector' do
      age_over_18 = mdl.claims.find_by!(identifier: 'age_over_18')

      expect(response.body).to include('Vérifier la majorité', 'Permis de conduire mobile · ', '1 donnée demandée', '<strong>1 certificat d’enregistrement</strong>')
      expect(response.body).to match(/value="#{age_over_18.id}"[^>]*checked="checked"/)
      expect(response.body).not_to include('Utilisation prévue affichée', 'Ajoutez une utilisation prévue pour voir l’aperçu.')
    end

    it 'links the preview to the privacy policy of the use' do
      expect(response.body).to include("href=\"#{use.effective_privacy_policy_url}\"", 'title="Politique de confidentialité - nouvelle fenêtre"')
    end

    it 'draws the use like the other panels of the request, with their background and padding' do
      expect(response.body).to include("class=\"#{Molecules::WalletRegistry::PanelComponent::CLASSES} usage-card\"")
    end
  end

  describe 'GET the step without use' do
    before do
      use.destroy!
      get step_path
    end

    it 'draws the empty state like the other panels of the request' do
      expect(response.body).to include("class=\"#{Molecules::WalletRegistry::PanelComponent::CLASSES}\" id=\"wallet-intended-uses-empty\"")
    end
  end

  describe 'the actions of the step' do
    it 'adds a use, keeps what was typed, opens the new use and focuses its name' do
      post uses_path, params: form_params(use_params({ 'name' => 'Majorité' }))

      new_use = stored_uses.last
      expect(stored_uses.map(&:name)).to eq(['Majorité', nil])
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to("#{step_path}#wallet-intended-uses")
      expect(flash[:wallet_step]).to eq('opened_use_id' => new_use.id, 'focus' => 'name')

      follow_redirect!
      expect(response.parsed_body.at("##{param_key}_wallet_intended_uses_attributes_#{new_use.id}_name")['autofocus']).to eq('autofocus')
    end

    it 'removes a use and its rows' do
      delete use_path, params: form_params

      expect(stored_uses).to be_empty
      expect(WalletRegistry::IntendedUseClaim.count).to eq(0)
      expect(response).to have_http_status(:see_other)
      expect(flash[:wallet_step]).to eq('opened_use_id' => nil, 'focus' => 'add_use')
    end

    it 'adds an attestation, keeps the data checked in the other ones, and focuses it' do
      age_over_18 = mdl.claims.find_by!(identifier: 'age_over_18')
      family_name = mdl.claims.find_by!(identifier: 'family_name')

      post rulebooks_path, params: { rulebook_id: pid.id }.merge(form_params(use_params(claim_ids: ['', age_over_18.id.to_s, family_name.id.to_s])))

      expect(stored_uses.first.active_requested_rulebooks.map(&:rulebook)).to eq([mdl, pid])
      expect(stored_uses.first.active_requested_rulebooks.first.claim_ids).to contain_exactly(age_over_18.id, family_name.id)
      expect(flash[:wallet_step]).to eq('opened_use_id' => use.id, 'focus' => "rulebook_#{pid.id}")
    end

    it 'removes an attestation and its data, and focuses the button to add one' do
      delete rulebook_path(mdl), params: form_params

      expect(stored_uses.first.credentials).to be_empty
      expect(WalletRegistry::IntendedUseClaim.count).to eq(0)
      expect(flash[:wallet_step]).to eq('opened_use_id' => use.id, 'focus' => 'add_rulebook')
    end

    it 'adds an attestation without the fields of the form, from the catalog page' do
      post rulebooks_path, params: { rulebook_id: pid.id }

      expect(stored_uses.first.active_requested_rulebooks.map(&:rulebook)).to eq([mdl, pid])
    end

    it 'keeps the public identifier of a use through its edits, and ignores one sent by the form' do
      identifier = use.identifier

      post uses_path, params: form_params(use_params({ 'name' => 'Majorité', 'identifier' => SecureRandom.uuid }))
      patch step_path, params: { param_key => { wallet_intended_uses_attributes: use_params({ 'purpose' => 'Vérifier votre âge avant la location.' }) } }

      expect(stored_uses.first.identifier).to eq(identifier)
      expect(stored_uses.map(&:identifier).uniq.size).to eq(2)
    end

    it 'records no event' do
      expect { post uses_path, params: form_params }.not_to change(AuthorizationRequestEvent, :count)
    end

    it 'finds no use of another request' do
      other_use = create(:authorization_request, :registre_wallet, applicant: user, organization:, fill_all_attributes: true).wallet_intended_uses.first

      delete authorization_request_form_wallet_intended_use_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, id: other_use.id)

      expect(response).to have_http_status(:not_found)
      expect(WalletRegistry::IntendedUse.exists?(other_use.id)).to be(true)
    end

    it 'finds no retired rulebook' do
      pid.update!(retired_at: Time.current)

      post rulebooks_path, params: { rulebook_id: pid.id }

      expect(response).to have_http_status(:not_found)
    end

    it 'comes back to the step with an error when the draft cannot be saved' do
      allow_any_instance_of(AuthorizationRequest::RegistreWallet).to receive(:save).and_return(false) # rubocop:disable RSpec/AnyInstance

      post uses_path, params: form_params

      expect(response).to redirect_to(/utilisations-prevues/)
      expect(flash[:error]).to eq('title' => 'Votre saisie n’a pas pu être enregistrée. Réessayez dans quelques instants.')
    end

    context 'when the request belongs to someone else' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, organization:, fill_all_attributes: true) }

      it 'refuses the action without a flash' do
        post uses_path

        expect(response).to have_http_status(:forbidden)
        expect(flash[:error]).to be_nil
      end
    end

    context 'with the CSRF protection of the browser' do
      around do |example|
        ActionController::Base.allow_forgery_protection = true
        example.run
      ensure
        ActionController::Base.allow_forgery_protection = false
      end

      it 'accepts the token of the page in the header, as Turbo sends it from a formaction button' do
        get step_path
        token = response.parsed_body.at('meta[name="csrf-token"]')['content']

        post uses_path, params: form_params, headers: { 'X-CSRF-Token' => token }

        expect(response).to have_http_status(:see_other)
        expect(stored_uses.size).to eq(2)
      end
    end
  end

  describe 'a request of another form' do
    let(:other_request) { create(:authorization_request, :api_entreprise, applicant: user, organization:) }

    it 'has no step action nor catalog' do
      post "/formulaires/api-entreprise/demande/#{other_request.id}/utilisations-prevues"
      expect(response).to have_http_status(:not_found)

      get "/formulaires/api-entreprise/demande/#{other_request.id}/utilisations-prevues/1/attestations"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'the catalog' do
    let(:catalog_path) { rulebooks_path }

    it 'fills the main window, with add buttons tied to the form of the step' do
      get catalog_path, headers: { 'Turbo-Frame' => 'main-modal-content' }

      expect(response.body).to include('<turbo-frame id="main-modal-content">', '2 attestations dans le catalogue de la Commission', 'Déjà ajoutée')
      expect(response.body).to include("formaction=\"#{rulebooks_path}?rulebook_id=#{pid.id}\"", "form=\"#{ActionView::RecordIdentifier.dom_id(authorization_request)}\"")
      expect(response.body).not_to include('<footer')
    end

    it 'searches without accents, on the server' do
      get catalog_path, params: { q: 'identite' }, headers: { 'Turbo-Frame' => 'wallet-catalog-results' }

      expect(response.body).to include('1 attestation dans le catalogue de la Commission', 'Données d’identification personnelle (PID)')
      expect(response.body).not_to include('Permis de conduire mobile')
    end

    it 'says when nothing matches' do
      get catalog_path, params: { q: 'iban' }

      expect(response.body).to include('Aucune attestation ne correspond à votre recherche.')
    end

    it 'is a full page without JavaScript, with its own add buttons and a way back' do
      get catalog_path

      expect(response.body).to include('<html', 'Ajouter une attestation à l’utilisation prévue « Vérifier la majorité »', 'Revenir à l’utilisation prévue')
      expect(response.body).to include("action=\"#{rulebooks_path}\"", "name=\"rulebook_id\" value=\"#{pid.id}\"")
    end

    it 'leads back to the use, with the focus on the button to add an attestation' do
      get catalog_path

      expect(flash[:wallet_step]).to eq('opened_use_id' => use.id, 'focus' => 'add_rulebook')
    end

    it 'leaves the step untouched when shown in the modal' do
      get catalog_path, headers: { 'Turbo-Frame' => 'main-modal-content' }

      expect(flash[:wallet_step]).to be_nil
    end

    it 'hides the retired rulebooks' do
      pid.update!(retired_at: Time.current)
      get catalog_path

      expect(response.body).not_to include('Données d’identification personnelle (PID)')
    end

    it 'refuses a use of another request' do
      other_use = create(:authorization_request, :registre_wallet, applicant: user, organization:, fill_all_attributes: true).wallet_intended_uses.first
      get authorization_request_form_wallet_intended_use_rulebooks_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, intended_use_id: other_use.id)

      expect(response).to have_http_status(:not_found)
    end

    context 'when the request belongs to someone else' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, organization:, fill_all_attributes: true) }

      it 'refuses to show the catalog' do
        get catalog_path

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'clicking « Suivant » with an incomplete use (CA3)' do
    before do
      patch step_path, params: { next: '', param_key => { wallet_intended_uses_attributes: use_params({ 'purpose' => 'ok' }, claim_ids: ['']) } }
    end

    let(:field_prefix) { "#{param_key}_wallet_intended_uses_attributes_#{use.id}_requested_rulebooks_attributes_#{use.active_requested_rulebooks.first.id}" }

    it 'stays on the step, with a summary linked to the fields' do
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('2 points à corriger avant de continuer')
      expect(response.body).to include('Vérifier la majorité : la finalité est trop courte.', "href=\"##{param_key}_wallet_intended_uses_attributes_#{use.id}_purpose\"")
      expect(response.body).to include('Vérifier la majorité : cochez au moins une donnée dans « Permis de conduire mobile ».', "href=\"##{field_prefix}_requested_claims\"", "id=\"#{field_prefix}_requested_claims\"")
    end

    it 'shows the message under the field, and keeps the unchecked box unchecked' do
      expect(response.body).to include("id=\"#{param_key}_wallet_intended_uses_attributes_#{use.id}_purpose\"", 'Expliquez à l’usager pourquoi vous demandez ces données, en 15 caractères au moins')
      expect(response.body).to include('0 donnée demandée')
    end
  end

  describe 'clicking « Suivant » with a complete use (CA1)' do
    before { patch step_path, params: { next: '', param_key => { wallet_intended_uses_attributes: use_params } } }

    it 'goes on to the contacts step' do
      expect(response).to redirect_to(authorization_request_form_build_path(form_uid: 'registre-wallet', authorization_request_id: authorization_request.id, id: 'contacts-de-l-organisation'))
    end

    it 'shows the use in the summary, which repeats the counter' do
      get summary_authorization_request_form_path(form_uid: 'registre-wallet', id: authorization_request.id)
      expect(response.body).to include('Les utilisations prévues des données', 'Vérifier la majorité', 'Plus de 18 ans', '1 certificat d’enregistrement')
      expect(response.body).to include('<dt class="contact-card__attribute-label">Période</dt><dd class="contact-card__attribute-value')
      expect(response.body).to include('<dt class="contact-card__attribute-label">Politique de confidentialité</dt>')
    end
  end
end
