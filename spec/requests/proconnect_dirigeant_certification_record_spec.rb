RSpec.describe 'Record of the ProConnect dirigeant certification' do
  let(:siret) { '32816124500027' }
  let(:organization) { create(:organization, siret:) }
  let(:user) { create(:user, skip_organization_creation: true) }
  let(:authenticated_at) { Time.zone.local(2026, 12, 16, 9, 30) }
  let(:session_claims) { { sid: 'session-proconnect-42', auth_time: authenticated_at.to_i } }
  let(:userinfo) do
    JSON::JWT.new(sub: user.external_id, email: user.email, given_name: user.given_name, usual_name: user.family_name, siret:, idp_id: 'fournisseur-dirigeant').to_s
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
  end

  def stub_token_endpoint(nonce:, acr:, claims: {})
    stub_proconnect_json(:post, '/token', {
      access_token: 'access-token',
      id_token: proconnect_signed_id_token({ sub: user.external_id, acr:, amr: %w[pop mfa], nonce:, **claims })
    })
  end

  def return_from_the_dirigeant_certification
    sign_in_params = proconnect_authorization_params('/auth/proconnect', parcours: 'dirigeant')
    stub_token_endpoint(nonce: sign_in_params['nonce'], acr: 'eidas1-mfa')
    get '/auth/proconnect/callback', params: { code: 'sign-in-code', state: sign_in_params['state'] }
    follow_redirect!

    dirigeant_params = Rack::Utils.parse_query(URI(response.location).query)
    stub_token_endpoint(nonce: dirigeant_params['nonce'], acr: OmniAuth::Strategies::ProconnectDirigeant::DIRIGEANT_ACR_VALUE, claims: session_claims)
    get '/auth/proconnect_dirigeant/callback', params: { code: 'dirigeant-code', state: dirigeant_params['state'] }
  end

  it 'keeps the ProConnect connection that certified the dirigeant' do
    return_from_the_dirigeant_certification

    expect(WalletRegistry::ExecutiveCertification.sole).to have_attributes(
      user:,
      organization:,
      siren: '328161245',
      siret:,
      sub: user.external_id,
      acr: OmniAuth::Strategies::ProconnectDirigeant::DIRIGEANT_ACR_VALUE,
      amr: %w[pop mfa],
      pro_connect_session_id: 'session-proconnect-42',
      identity_provider_id: 'fournisseur-dirigeant',
      authenticated_at:,
      retention_policy: 'registre_wallet',
      keep_until: nil
    )
  end

  it 'keeps a single certification when the dirigeant is verified again in the same ProConnect session' do
    return_from_the_dirigeant_certification
    first_certification = WalletRegistry::ExecutiveCertification.sole

    travel(1.minute) { return_from_the_dirigeant_certification }

    expect(WalletRegistry::ExecutiveCertification.sole).to have_attributes(id: first_certification.id, certified_at: first_certification.certified_at)
  end

  context 'when the id_token carries no authentication time' do
    let(:session_claims) { { sid: 'session-proconnect-42' } }

    it 'still records the certification' do
      return_from_the_dirigeant_certification

      expect(WalletRegistry::ExecutiveCertification.sole).to have_attributes(pro_connect_session_id: 'session-proconnect-42', authenticated_at: nil)
    end
  end

  context 'when the id_token carries no ProConnect session' do
    let(:session_claims) { { auth_time: authenticated_at.to_i } }

    it 'records nothing and says why' do
      return_from_the_dirigeant_certification

      expect(WalletRegistry::ExecutiveCertification.count).to eq(0)
      expect(flash[:dirigeant_verification]).to include('status' => 'failure', 'reason' => 'proconnect_session_missing')
    end
  end
end
