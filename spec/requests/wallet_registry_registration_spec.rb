RSpec.describe 'Wallet registry, registration of an organization' do
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, last_submitted_at: 1.day.ago) }
  let(:verifier) { create(:user, :wallet_verifier) }

  before do
    WalletRegistry::IdentityCheck::POINTS.each do |point|
      create(:wallet_identity_check, authorization_request:, user: verifier, point:, result: 'conforming')
    end
    sign_in(verifier)
  end

  it 'does not blame the identity points when the request refuses to be registered' do
    allow(RegisterWalletOrganization).to receive(:call).and_return(Interactor::Context.new(error: { key: :trigger_event_failed }).tap { |context| context.instance_variable_set(:@failure, true) })

    post verification_wallet_registry_request_registration_path(authorization_request)

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include('L’inscription n’a pas pu être enregistrée')
    expect(response.body).not_to include('Tous les points d’identité doivent être conformes')
  end
end
