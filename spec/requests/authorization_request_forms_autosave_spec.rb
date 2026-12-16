RSpec.describe 'Autosave of an authorization request draft' do
  subject(:autosave) do
    patch authorization_request_form_autosave_path(form_uid: authorization_request.form_uid, authorization_request_id: authorization_request.id, step:),
      params: { param_key => attributes },
      headers: { 'Accept' => 'text/vnd.turbo-stream.html' }

    response
  end

  let(:user) { create(:user) }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user) }
  let(:param_key) { authorization_request.model_name.param_key }
  let(:attributes) { { wallet_website_url: 'https://www.clamart.fr' } }
  let(:step) { 'wallet_organization' }

  let(:signed_in) { true }

  before { sign_in(user) if signed_in }

  def stream_target(method, target)
    stream = Nokogiri::HTML5.fragment(response.body).at_css(%(turbo-stream[action="replace"][method="#{method}"][target="#{target}"]))

    stream && Nokogiri::HTML5.fragment(stream.at_css('template').inner_html)
  end

  context 'with the wallet registry, which enables autosave' do
    it 'saves the incomplete draft and refreshes the last save time' do
      expect(autosave).to have_http_status(:ok)
      expect(response.body).to include('wallet-saved-at', 'Brouillon enregistré à')
      expect(authorization_request.reload.wallet_website_url).to eq('https://www.clamart.fr')
    end

    context 'with a badly formatted value' do
      let(:attributes) { { wallet_website_url: 'http://www.clamart.fr', wallet_support_email: 'contact@clamart.fr' } }

      it 'saves every value as typed, the format being checked when the step is validated' do
        expect(autosave).to have_http_status(:ok)
        expect([authorization_request.reload.wallet_support_email, authorization_request.wallet_website_url]).to eq(['contact@clamart.fr', 'http://www.clamart.fr'])
      end
    end

    context 'when the service name changes' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user, wallet_service_name: 'Vélo Été', wallet_service_identifier: 'velo-ete') }
      let(:attributes) { { wallet_service_name: 'Vélo Été Lyon', wallet_service_identifier: 'velo-ete' } }
      let(:step) { 'wallet_service' }

      it 'sends back the identifier proposed from the new name' do
        autosave

        expect(stream_target(:morph, 'wallet-service-identifier').at_css('input')['value']).to eq('velo-ete-lyon')
      end

      it 'sends back the comparison of the name with Sirene' do
        autosave

        expect(stream_target(:morph, 'wallet-service-name-check')).to be_present
      end

      context 'when saved from a step which is not the service one' do
        let(:step) { 'wallet_organization' }

        it 'only refreshes the last save time' do
          autosave

          expect(response.body).not_to include('wallet-service-name-check', 'wallet-service-identifier')
        end
      end

      context 'when saved from a step which is not one of the form' do
        let(:step) { '../../layouts/application' }

        it 'only refreshes the last save time' do
          expect(autosave).to have_http_status(:ok)
          expect(response.body).not_to include('wallet-service-name-check', 'wallet-service-identifier')
        end
      end
    end

    context 'when the applicant types an identifier' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user, wallet_service_name: 'Vélo Été', wallet_service_identifier: 'velo-ete') }
      let(:attributes) { { wallet_service_identifier: 'Mon_Service' } }
      let(:step) { 'wallet_service' }

      it 'leaves the field as typed, with its format message' do
        autosave

        expect(response.body).not_to include('wallet-service-identifier')
      end
    end

    context 'when another field changes' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user, wallet_service_name: 'Vélo Été', wallet_service_identifier: 'velo-ete') }
      let(:attributes) { { wallet_service_description: 'Location de vélos à Lyon.' } }
      let(:step) { 'wallet_service' }

      it 'leaves the service name check and the identifier as they are on the page' do
        autosave

        expect(response.body).not_to include('wallet-service-name-check', 'wallet-service-identifier')
      end
    end

    context 'when saved from the intended uses step' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user, fill_all_attributes: true) }
      let(:use) { authorization_request.wallet_intended_uses.first }
      let(:attributes) { { wallet_intended_uses_attributes: { '0' => { id: use.id, purpose: 'Vérifier l’âge avant de louer un vélo.' } } } }
      let(:step) { 'wallet_intended_uses' }

      it 'refreshes the preview of each use, and the summary of its card' do
        autosave

        preview = Nokogiri::HTML5.fragment(response.body).at_css(%(turbo-stream[action="update"][target="wallet-preview-#{use.id}"]))
        expect(preview.at_css('template').inner_html).to include('Vérifier l’âge avant de louer un vélo.', 'Plus de 18 ans')
        expect(response.body).to include(%(turbo-stream action="replace" target="wallet-card-summary-#{use.id}"))
      end

      context 'when another tab removed a use or an attestation in the meantime' do
        let(:attributes) do
          {
            wallet_intended_uses_attributes: {
              '0' => { id: use.id, purpose: 'Vérifier l’âge avant de louer un vélo.', requested_rulebooks_attributes: { '0' => { id: 0, claim_ids: [] } } },
              '1' => { id: 0, name: 'Supprimée dans un autre onglet' }
            }
          }
        end

        it 'saves the rest, and ignores what no longer exists' do
          expect(autosave).to have_http_status(:ok)
          expect(use.reload.purpose).to eq('Vérifier l’âge avant de louer un vélo.')
          expect(authorization_request.wallet_intended_uses.reload.map(&:name)).not_to include('Supprimée dans un autre onglet')
        end
      end

      context 'when the applicant checks data and renames the use before opening a confirmation' do
        let(:requested_rulebook) { use.active_requested_rulebooks.first }
        let(:checked_claim_ids) { requested_rulebook.rulebook.claims.first(3).map(&:id) }
        let(:attributes) do
          {
            wallet_intended_uses_attributes: {
              '0' => { id: use.id, name: 'Louer un vélo', requested_rulebooks_attributes: { '0' => { id: requested_rulebook.id, claim_ids: checked_claim_ids } } }
            }
          }
        end

        it 'refreshes the name and the counts of the confirmations of the use and of its attestations' do
          autosave

          streams = Nokogiri::HTML5.fragment(response.body).css('turbo-stream[action="update"]').to_h { |stream| [stream['target'], stream.at_css('template').text.strip] }
          remove_modal_id = "wallet-remove-rulebook-#{use.id}-#{requested_rulebook.rulebook_id}"
          expect(streams).to include(
            "wallet-delete-use-#{use.id}-title" => 'Supprimer l’utilisation prévue « Louer un vélo » ?',
            "wallet-delete-use-#{use.id}-detail" => '1 attestation, 3 données demandées. Sa finalité et sa politique de confidentialité seront aussi retirées de la demande.',
            "#{remove_modal_id}-detail" => 'Les 3 données cochées dans cette attestation seront aussi retirées de l’utilisation « Louer un vélo ».'
          )
        end
      end

      context 'with uses sent without an id, which only the step actions may create' do
        let(:attributes) do
          { wallet_intended_uses_attributes: (0..99).to_h { |index| [index.to_s, { name: "Forgée #{index}" }] } }
        end

        before { use }

        it 'creates none of them' do
          expect { autosave }.not_to change(WalletRegistry::IntendedUse, :count)
          expect(response).to have_http_status(:ok)
        end
      end

      context 'with an attestation sent without an id' do
        let(:attributes) do
          { wallet_intended_uses_attributes: { '0' => { id: use.id, requested_rulebooks_attributes: { '0' => { claim_ids: [] } } } } }
        end

        before { use }

        it 'creates no attestation' do
          expect { autosave }.not_to change(WalletRegistry::IntendedUseRulebook, :count)
          expect(response).to have_http_status(:ok)
        end
      end

      context 'with several uses carrying attestations' do
        let!(:other_use) do
          authorization_request.wallet_intended_uses.build(name: 'Ouvrir un compte client').tap do |draft_use|
            draft_use.add_rulebook(WalletRegistry::Rulebook.available.find_by!(identifier: 'pid'))
            draft_use.save!(validate: false)
          end
        end

        it 'renders every use without N+1 queries on their attestations' do
          expect(autosave).to have_http_status(:ok)
          expect(response.body).to include("wallet-preview-#{use.id}", "wallet-preview-#{other_use.id}")
        end
      end

      it 'renders the name of the use, its totals and the counts of checked data' do
        autosave

        streams = Nokogiri::HTML5.fragment(response.body).css('turbo-stream[action="update"]').to_h { |stream| [stream['target'], stream.at_css('template').text.strip] }
        requested_rulebook = use.active_requested_rulebooks.first
        expect(streams).to include(
          "usage-#{use.id}-title" => 'Vérifier la majorité',
          "wallet-preview-use-#{use.id}" => 'Vérifier la majorité',
          "usage-#{use.id}-totals" => '1 attestation, 1 donnée demandée',
          "usage-#{use.id}-data-totals" => '1 attestation, 1 donnée demandée',
          "rulebook-#{requested_rulebook.id}-count" => '1 donnée demandée'
        )
        expect(streams.values_at(*requested_rulebook.groups.each_index.map { |index| "rulebook-#{requested_rulebook.id}-group-#{index}-count" })).to include('1 donnée cochée')
      end
    end

    it 'creates no event' do
      expect { autosave }.not_to change(AuthorizationRequestEvent, :count)
    end

    it 'sends no email' do
      expect { autosave }.not_to have_enqueued_mail
    end

    it 'sends no webhook' do
      expect { autosave }.not_to have_enqueued_job(DeliverAuthorizationRequestWebhookJob)
    end
  end

  context 'with a definition without autosave' do
    let(:authorization_request) { create(:authorization_request, :api_entreprise, applicant: user) }
    let(:attributes) { { intitule: 'Nouveau titre' } }

    it 'refuses without a flash message' do
      expect(autosave).to have_http_status(:forbidden)
      expect(flash[:error]).to be_nil
      expect(authorization_request.reload.intitule).not_to eq('Nouveau titre')
    end
  end

  context 'with an archived draft' do
    before { authorization_request.update!(state: 'archived') }

    it { expect(autosave).to have_http_status(:forbidden) }
  end

  context 'with a draft of another user' do
    let(:authorization_request) { create(:authorization_request, :registre_wallet) }

    it { expect(autosave).to have_http_status(:forbidden) }
  end

  context 'when the session has ended' do
    let(:signed_in) { false }

    it 'answers unauthorized instead of the sign in page' do
      expect(autosave).to have_http_status(:unauthorized)
    end

    it 'does not come back to the autosave address after sign in' do
      autosave

      expect(session[:return_to_after_sign_in]).to be_nil
    end
  end
end
