RSpec.describe 'Return after a sign in refused by ProConnect' do
  let(:refusal_title) { I18n.t('sessions.proconnect_level_required.title') }
  let(:wallet_start_path) do
    get '/demandes/registre-wallet/nouveau?eligibility_confirmed=true&parcours=dirigeant'
    response.parsed_body.at_css('input[name="return_to"]')['value']
  end

  around do |example|
    OmniAuth.config.test_mode = false
    example.run
  ensure
    OmniAuth.config.test_mode = true
  end

  before do
    allow(Sentry).to receive(:capture_message)
    stub_proconnect_oidc_endpoints(id_token: nil, userinfo: JSON::JWT.new(sub: 'sub').to_s)
  end

  def refuse_with_an_error(error: 'access_denied', **sign_in_params)
    state = proconnect_authorization_params('/auth/proconnect', sign_in_params)['state']
    get '/auth/proconnect/callback', params: { error:, state: }
    follow_redirect!
  end

  def refuse_with_an_insufficient_level(**sign_in_params)
    authorization_params = proconnect_authorization_params('/auth/proconnect', sign_in_params)
    id_token = proconnect_signed_id_token({ sub: 'sub', acr: 'eidas0-mfa', nonce: authorization_params['nonce'] })
    stub_proconnect_json(:post, '/token', { access_token: 'access-token', id_token: })
    get '/auth/proconnect/callback', params: { code: 'code', state: authorization_params['state'] }
  end

  %i[refuse_with_an_error refuse_with_an_insufficient_level].each do |refusal|
    context "with #{refusal}" do
      it 'sends a dirigeant back to the wallet start page, with the message and the dirigeant button' do
        public_send(refusal, parcours: 'dirigeant', return_to: wallet_start_path)

        expect(response).to redirect_to(wallet_start_path)
        follow_redirect!
        expect(response.body.scan(refusal_title).size).to eq(1)
        expect(response.body).to match(/<input[^>]*name="parcours"[^>]*value="dirigeant"/)
      end

      it 'sends a dirigeant without return_to back to the verification page, with the message' do
        public_send(refusal, parcours: 'dirigeant')

        expect(response).to redirect_to(dirigeant_verification_path)
        follow_redirect!
        expect(response.body.scan(refusal_title).size).to eq(1)
        expect(response.body).to include('id="sign_in_as_dirigeant"')
      end

      it 'does not follow a return_to on another host' do
        public_send(refusal, return_to: 'https://example.com/demandes')

        expect(response).to redirect_to(connexion_path)
      end
    end
  end

  %w[server_error temporarily_unavailable].each do |error|
    it "asks to try again after a #{error}, without blaming the identity" do
      refuse_with_an_error(error:)
      follow_redirect!

      expect(response.body).to include(I18n.t('sessions.failure.title'))
      expect(response.body).not_to include(refusal_title)
    end
  end
end
