RSpec.describe 'Return of the ProConnect dirigeant certification through the sign in callback' do
  let(:siret) { '32816124500027' }
  let(:organization) { create(:organization, siret:) }
  let(:user) { create(:user, skip_organization_creation: true) }
  let(:return_to) { '/demandes/registre-wallet/nouveau' }
  let(:token_endpoint) { 'https://test.proconnect.gouv.fr/token' }
  let(:userinfo) do
    JSON::JWT.new(
      sub: user.external_id,
      email: user.email,
      given_name: user.given_name,
      usual_name: user.family_name,
      siret:,
      idp_id: IdentityProvider::PRO_CONNECT_IDENTITY_PROVIDER_UID
    ).to_s
  end

  around do |example|
    OmniAuth.config.test_mode = false
    example.run
  ensure
    OmniAuth.config.test_mode = true
  end

  before do
    user.add_to_organization(organization, current: true, verified: true)
    stub_proconnect_oidc_endpoints(id_token: nil, userinfo:)
    sign_in_through_proconnect
  end

  def stub_token_endpoint(nonce:, acr:)
    stub_proconnect_json(:post, '/token', {
      access_token: 'access-token',
      id_token: proconnect_signed_id_token({ sub: user.external_id, acr:, amr: %w[pop mfa], sid: 'session-proconnect-42', nonce: })
    })
  end

  def sign_in_through_proconnect
    sign_in_params = proconnect_authorization_params('/auth/proconnect')
    stub_token_endpoint(nonce: sign_in_params['nonce'], acr: 'eidas1-mfa')
    get '/auth/proconnect/callback', params: { code: 'sign-in-code', state: sign_in_params['state'] }
  end

  def start_dirigeant_certification
    proconnect_authorization_params('/auth/proconnect_dirigeant', return_to:).tap do |dirigeant_params|
      stub_token_endpoint(nonce: dirigeant_params['nonce'], acr: OmniAuth::Strategies::ProconnectDirigeant::DIRIGEANT_ACR_VALUE)
      WebMock.reset_executed_requests!
    end
  end

  context 'when the state is the one of the dirigeant certification' do
    subject(:return_from_proconnect) do
      get '/auth/proconnect/callback', params: { code: 'dirigeant-code', state: dirigeant_params['state'] }
    end

    let!(:dirigeant_params) { start_dirigeant_certification }

    it 'hands the untouched code over to the dirigeant callback' do
      return_from_proconnect

      expect(response).to redirect_to("/auth/proconnect_dirigeant/callback?code=dirigeant-code&state=#{dirigeant_params['state']}")
      expect(a_request(:post, token_endpoint)).not_to have_been_made
    end

    it 'certifies the dirigeant and sends them back to the page of origin' do
      return_from_proconnect
      follow_redirect!

      expect(response).to redirect_to(return_to)
      expect(flash[:dirigeant_verification]).to include('status' => 'success')
    end

    it 'exchanges the code with the redirect_uri sent to ProConnect' do
      return_from_proconnect
      follow_redirect!

      expect(a_request(:post, token_endpoint).with(body: hash_including('code' => 'dirigeant-code', 'redirect_uri' => dirigeant_params['redirect_uri']))).to have_been_made.once
    end

    it 'certifies the dirigeant without rotating the signed in session nor its id_token' do
      signed_in_session = session.to_hash.slice('session_id', 'user_id', 'omniauth.pc.id_token')

      return_from_proconnect
      follow_redirect!

      expect(flash[:dirigeant_verification]).to include('status' => 'success')
      expect(signed_in_session.keys).to contain_exactly('session_id', 'user_id', 'omniauth.pc.id_token')
      expect(session.to_hash).to include(signed_in_session)
    end

    it 'still rejects an id_token issued for another request' do
      stub_token_endpoint(nonce: 'replayed-nonce', acr: OmniAuth::Strategies::ProconnectDirigeant::DIRIGEANT_ACR_VALUE)

      return_from_proconnect
      follow_redirect!

      expect(response).to redirect_to(%r{\A/auth/failure\?message=invalid_id_token.*strategy=proconnect_dirigeant})
    end
  end

  context 'when ProConnect returns an error with the state of the dirigeant certification' do
    it 'sends the user back to the page of origin with the failure' do
      get '/auth/proconnect/callback', params: { error: 'access_denied', state: start_dirigeant_certification['state'] }
      3.times { follow_redirect! }

      expect(request.fullpath).to eq(return_to)
      expect(response).to have_http_status(:ok)
      expect(flash[:dirigeant_verification]).to include('status' => 'failure', 'reason' => 'proconnect_error')
    end
  end

  context 'when a sign in is started while a dirigeant certification is pending' do
    it 'signs the user in' do
      start_dirigeant_certification
      sign_in_through_proconnect

      expect(response).to redirect_to(dashboard_path)
    end
  end

  [
    ['unknown', { state: 'forged-state' }],
    ['empty', { state: '' }],
    ['missing', {}]
  ].each do |description, state_params|
    context "when the state is #{description}" do
      it 'rejects the return as a failed sign in, without exchanging the code' do
        start_dirigeant_certification
        get '/auth/proconnect/callback', params: { code: 'code', **state_params }

        expect(response).to redirect_to(%r{\A[^?]*/auth/failure\?message=csrf_detected&.*strategy=proconnect\z})
        expect(a_request(:post, token_endpoint)).not_to have_been_made
      end
    end
  end

  context 'when the state is empty and no dirigeant certification was started' do
    it 'rejects the return as a failed sign in' do
      get '/auth/proconnect/callback', params: { code: 'code', state: '' }

      expect(response).to redirect_to(%r{\A[^?]*/auth/failure\?message=csrf_detected&.*strategy=proconnect\z})
    end
  end
end
