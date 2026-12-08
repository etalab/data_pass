RSpec.describe 'Wallet registry, history of the applicant' do
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted) }
  let(:applicant) { authorization_request.applicant }
  let(:verifier) { create(:user, :wallet_verifier) }

  before do
    create(:authorization_request_event, :wallet_identity_check, authorization_request:, user: verifier, point: 'website', result: 'non_conforming', reason: 'Le site reprend la charte d’un autre organisme')
    sign_in(applicant)
    get authorization_request_events_path(authorization_request)
  end

  it 'keeps the identity checks of the verifier, and their reasons, out of the history of the applicant' do
    expect(response).to have_http_status(:ok)
    expect(response.body).not_to include('Le site reprend la charte d’un autre organisme', verifier.family_name)
  end
end
