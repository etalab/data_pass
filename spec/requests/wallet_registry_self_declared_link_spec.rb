RSpec.describe 'Wallet registry for an agent who linked themself to a public organization' do
  let(:user) { create(:user, skip_organization_creation: true) }
  let(:organization) { create(:organization, siret: '21920023500014') }

  before do
    user.add_to_organization(organization, current: true).update!(manual: true, verified: false)
    sign_in(user)
  end

  it 'refuses the registration on the start page' do
    get '/demandes/registre_wallet/nouveau'

    expect(response.parsed_body.at_css('#wallet_registry_refusal').text).to include('D’après ProConnect, vous avez rattaché vous-même votre compte').and(include('registre.portefeuille@data.gouv.fr'))
  end

  it 'does not open the introduction' do
    get '/formulaires/registre-wallet/demande/nouveau'

    expect(response).to redirect_to('/demandes/registre_wallet/nouveau')
  end
end
