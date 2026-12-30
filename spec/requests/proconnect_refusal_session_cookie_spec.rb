RSpec.describe 'Session cookie after a sign in refused by ProConnect' do
  include ActiveSupport::Testing::TimeHelpers

  let(:user) { create(:user) }
  let(:browser_cookie_size_limit) { 4_096 }
  let(:claims_bringing_the_jwt_to_about_1_2_kb) { { padding: SecureRandom.alphanumeric(300) } }
  let(:userinfo) do
    JSON::JWT.new(
      sub: user.external_id,
      email: user.email,
      given_name: user.given_name,
      usual_name: user.family_name,
      siret: user.current_organization.siret,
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
    stub_proconnect_oidc_endpoints(id_token: nil, userinfo:)
    sign_in_with_acr('eidas1-mfa')
    travel_to(13.hours.from_now)
    get dashboard_show_path('demandes')
  end

  def sign_in_with_acr(acr)
    authorization_params = proconnect_authorization_params('/auth/proconnect')
    id_token = proconnect_signed_id_token({ sub: user.external_id, acr:, amr: %w[pop mfa], sid: 'session-proconnect-42', nonce: authorization_params['nonce'], **claims_bringing_the_jwt_to_about_1_2_kb })
    stub_proconnect_json(:post, '/token', { access_token: 'access-token', id_token: })
    get '/auth/proconnect/callback', params: { code: 'authorization-code', state: authorization_params['state'] }
  end

  def return_from_proconnect_with_an_error
    authorization_params = proconnect_authorization_params('/auth/proconnect')
    get '/auth/proconnect/callback', params: { error: 'access_denied', state: authorization_params['state'] }
    follow_redirect!
  end

  def session_cookie_size
    response.headers['Set-Cookie'].to_s.split("\n").find { |cookie| cookie.include?('_session=') }.to_s.bytesize
  end

  shared_examples 'a refusal fitting in the session cookie' do
    it 'keeps the session cookie below the 4 KB browser limit' do
      expect(response).to redirect_to(connexion_path)
      expect(session[:return_to_after_sign_in]).to eq(dashboard_show_url('demandes'))
      expect(session_cookie_size).to be_between(1, browser_cookie_size_limit)
    end

    it 'explains the refusal once on the sign-in page' do
      follow_redirect!
      expect(response.body).to include(I18n.t('sessions.proconnect_level_required.title'), 'FranceConnect', 'datapass@api.gouv.fr')

      get connexion_path
      expect(response.body).not_to include(I18n.t('sessions.proconnect_level_required.title'))
    end
  end

  context 'when ProConnect returns an error after an expired session' do
    before { return_from_proconnect_with_an_error }

    it_behaves_like 'a refusal fitting in the session cookie'
  end

  context 'when ProConnect returns an insufficient level after an expired session' do
    before { sign_in_with_acr('eidas0-mfa') }

    it_behaves_like 'a refusal fitting in the session cookie'
  end
end
