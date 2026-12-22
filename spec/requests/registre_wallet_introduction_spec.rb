RSpec.describe 'Wallet registry introduction' do
  let(:user) { create(:user, skip_organization_creation: true) }
  let(:non_diffusible_warning) { 'Votre organisation est non diffusible dans le répertoire Sirene : son nom et son SIREN seront publiés au registre, mais pas son adresse d’établissement.' }

  before do
    user.add_to_organization(organization, current: true, verified: true)
    sign_in(user)
    OmniAuth.config.mock_auth[:proconnect_dirigeant] = OmniAuth::AuthHash.new(
      provider: :proconnect_dirigeant,
      uid: user.external_id,
      info: { email: user.email },
      extra: {
        acr: OmniAuth::Strategies::ProconnectDirigeant::DIRIGEANT_ACR_VALUE,
        sid: 'session-proconnect',
        raw_info: { sub: user.external_id, siret: organization.siret }
      }
    )
    get '/auth/proconnect_dirigeant/callback'
    get '/formulaires/registre-wallet/demande/nouveau'
  end

  after { OmniAuth.config.mock_auth[:proconnect_dirigeant] = nil }

  context 'when the organization is non diffusible in Sirene (DPP-206 RG8)' do
    let(:organization) { create(:organization, siret: '12345678900023') }

    it 'warns that its establishment address will not be published' do
      expect(response.parsed_body.at_css('#wallet_registry_non_diffusible').text.squish).to eq(non_diffusible_warning)
    end
  end

  context 'when the organization is diffusible' do
    let(:organization) { create(:organization, siret: '32816124500027') }

    it 'does not warn about the address' do
      expect(response.parsed_body.at_css('#wallet_registry_capacity')).to be_present
      expect(response.parsed_body.at_css('#wallet_registry_non_diffusible')).to be_nil
    end
  end
end
