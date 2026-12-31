RSpec.describe 'ProConnect logout after a refused account' do
  let(:sub) { 'sub-already-known' }
  let(:page_opened_before_signing_in) { '/demandes' }
  let(:browser_cookie_size_limit) { 4_096 }
  let(:claims_bringing_the_jwt_to_about_1_2_kb) { { padding: SecureRandom.alphanumeric(300) } }
  let(:userinfo) do
    JSON::JWT.new(
      sub:,
      email: 'new-address@example.com',
      given_name: 'Jean',
      usual_name: 'Dupont',
      siret: '21920023500014',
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
    create(:user, email: 'old-address@example.com', external_id: sub)
    stub_proconnect_oidc_endpoints(id_token: nil, userinfo:)

    get page_opened_before_signing_in
    sign_in_with_the_refused_account
  end

  def sign_in_with_the_refused_account
    authorization_params = proconnect_authorization_params('/auth/proconnect')
    stub_proconnect_json(:post, '/token', {
      access_token: 'access-token',
      id_token: proconnect_signed_id_token({ sub:, acr: 'eidas1-mfa', amr: %w[pop mfa], nonce: authorization_params['nonce'], **claims_bringing_the_jwt_to_about_1_2_kb })
    })
    get '/auth/proconnect/callback', params: { code: 'code', state: authorization_params['state'] }
  end

  def session_cookie_size
    response.headers['Set-Cookie'].to_s.split("\n").find { |cookie| cookie.include?('_session=') }.to_s.bytesize
  end

  it 'offers to log out of ProConnect, and still gives the support address' do
    follow_redirect!

    alert = Capybara.string(response.body).find('.fr-alert--error')
    expect(alert).to have_link('Se déconnecter de ProConnect', href: '/auth/proconnect/logout')
    expect(alert).to have_text('datapass@api.gouv.fr')
  end

  it 'closes the ProConnect session of the refused account' do
    refused_account_id_token = session['omniauth.pc.id_token']

    get '/auth/proconnect/logout'

    logout_params = Rack::Utils.parse_query(URI(response.location).query)
    expect(refused_account_id_token).to be_present
    expect(logout_params['id_token_hint']).to eq(refused_account_id_token)
  end

  context 'when the user arrived through a prefilled form link' do
    let(:page_opened_before_signing_in) do
      "/formulaires/api-entreprise-socle-de-base/demande/nouveau?#{{ intitule: 'Mon projet', cadre_juridique_url: 'https://legifrance.gouv.fr/foo' }.to_query}"
    end

    it 'keeps the session cookie below the 4 KB browser limit' do
      expect(session_cookie_size).to be_between(1, browser_cookie_size_limit)
    end
  end
end
