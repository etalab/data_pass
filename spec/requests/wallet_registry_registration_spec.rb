RSpec.describe 'Wallet registry, registration of an organization' do
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, last_submitted_at: 1.day.ago) }
  let(:verifier) { create(:user, :wallet_verifier) }

  before do
    WalletRegistry::IdentityCheck::POINTS.each do |point|
      create(:wallet_identity_check, authorization_request:, user: verifier, point:, result: 'conforming')
    end
    sign_in(verifier)
  end

  context 'when the decisions of the verifier are not open' do
    it 'refuses the registration by its address' do
      post verification_wallet_registry_request_registration_path(authorization_request)

      expect(response).to have_http_status(:redirect)
      expect(authorization_request.reload.state).to eq('submitted')
    end

    it 'does not call the registration' do
      allow(RegisterWalletOrganization).to receive(:call)

      post verification_wallet_registry_request_registration_path(authorization_request)

      expect(RegisterWalletOrganization).not_to have_received(:call)
    end

    it 'keeps the page of the request and its verification tab' do
      get verification_wallet_registry_request_path(authorization_request, onglet: 'verification')

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include('Inscrire l’organisation')
    end
  end

  context 'when the decisions of the verifier are open' do
    before { Setting.set(:wallet_registry_verifier_decisions_open, 'true') }

    it 'does not blame the identity points when the request refuses to be registered' do
      allow(RegisterWalletOrganization).to receive(:call).and_return(Interactor::Context.new(error: { key: :trigger_event_failed }).tap { |context| context.instance_variable_set(:@failure, true) })

      post verification_wallet_registry_request_registration_path(authorization_request)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('L’inscription n’a pas pu être enregistrée')
      expect(response.body).not_to include('Tous les points d’identité doivent être conformes')
    end
  end
end
