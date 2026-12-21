RSpec.describe AuthorizationRequestDecorator, type: :decorator do
  describe '#prefilled_data?' do
    subject { authorization_request.decorate.prefilled_data?(keys) }

    let(:authorization_request) { create(:authorization_request, authorization_request_form, fill_all_attributes: true) }
    let(:keys) { authorization_request.data.keys }

    context 'with a simple authorization request which has no prefilled_data nor scopes on his config' do
      let(:authorization_request_form) { :hubee_cert_dc }

      it { is_expected.to be(false) }
    end

    context 'with an authorization request which has prefilled data' do
      let(:authorization_request_form) { :api_entreprise_mgdis }

      context 'when keys match prefilled data' do
        let(:keys) { %w[intitule] }

        it { is_expected.to be(true) }
      end

      context 'when keys do not match prefilled data' do
        let(:keys) { %w[responsable_traitement_email] }

        it { is_expected.to be(false) }
      end
    end

    describe 'with an authorization request which has scopes' do
      context 'when form has prefilled scopes' do
        let(:authorization_request_form) { :api_entreprise_mgdis }

        context 'when keys include scopes' do
          let(:keys) { %w[invalid scopes] }

          it { is_expected.to be(true) }
        end

        context 'when keys do not include scopes' do
          let(:keys) { %w[invalid] }

          it { is_expected.to be(false) }
        end
      end

      context 'when form has no prefilled scopes (non-regression test)' do
        let(:authorization_request_form) { :api_impot_particulier_production_editeur }

        context 'when keys include scopes' do
          let(:keys) { %w[invalid scopes] }

          it { is_expected.to be(false) }
        end
      end
    end
  end

  describe '#humanized_contact_types_for' do
    subject { authorization_request.decorate.humanized_contact_types_for(user) }

    let(:user) { build(:user) }
    let(:authorization_request) { build(:authorization_request, authorization_request_trait, contact_technique_email: user.email) }

    context 'when the form renames the technical contact to RSSI' do
      let(:authorization_request_trait) { :services_cisirh }

      it { is_expected.to eq(['RSSI']) }
    end

    context 'when the form keeps the default wording' do
      let(:authorization_request_trait) { :api_particulier }

      it { is_expected.to eq(['contact technique']) }
    end
  end

  describe '#card_name' do
    subject { authorization_request.decorate.card_name }

    context 'when the request has a title' do
      let(:authorization_request) { build(:authorization_request, :api_entreprise, intitule: 'Marchés publics') }

      it { is_expected.to eq('Marchés publics') }
    end

    context 'when a registry request names its service' do
      let(:authorization_request) { build(:authorization_request, :registre_wallet, wallet_service_name: 'Portail des aînés') }

      it { is_expected.to eq('Portail des aînés') }
    end
  end

  describe '#card_description' do
    subject { authorization_request.decorate.card_description }

    context 'with an authorization request' do
      let(:authorization_request) { build(:authorization_request, :api_entreprise) }

      it { is_expected.to eq("Demande d'habilitation à API Entreprise via le cas d’usage #{authorization_request.form.name}") }
    end

    context 'with a registry request, which names no use case' do
      let(:authorization_request) { build(:authorization_request, :registre_wallet) }

      it { is_expected.to eq('Demande d’enregistrement au registre des parties utilisatrices du wallet') }
    end
  end

  describe '#transferred_subject' do
    subject(:decorated) { authorization_request.decorate }

    context 'when the request never gave rise to an authorization' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :submitted) }

      it 'transfers a request identified by its request number' do
        expect(decorated.transferred_subject).to have_attributes(kind: :demande, formatted_id: authorization_request.formatted_id)
      end
    end

    context 'when the request gave rise to an authorization' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated) }

      it 'transfers an authorization identified by its authorization number' do
        expect(decorated.transferred_subject).to have_attributes(kind: :habilitation, formatted_id: authorization_request.latest_authorization.formatted_id)
      end
    end
  end

  describe '#status_badge' do
    subject(:badge) { authorization_request.decorate.status_badge }

    context 'with a submitted wallet registry request' do
      let(:authorization_request) { build(:authorization_request, :registre_wallet, :submitted) }

      it 'speaks of verification' do
        expect(badge).to include('En cours de vérification')
      end
    end

    context 'with a registered wallet registry request' do
      let(:authorization_request) { build(:authorization_request, :registre_wallet, :submitted, state: 'validated') }

      it 'says the organization is registered' do
        expect(badge).to include('Inscrit')
      end
    end

    context 'with a submitted authorization request' do
      let(:authorization_request) { build(:authorization_request, :api_entreprise, :submitted) }

      it 'keeps the shared wording' do
        expect(badge).to include('En cours d&#39;instruction')
      end
    end
  end
end
