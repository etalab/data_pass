RSpec.describe 'Wallet registry for an executive certified for another company' do
  let(:user) { create(:user, skip_organization_creation: true) }
  let(:certified_company) { create(:organization, siret: '80761229600044') }
  let(:current_company) { create(:organization, siret: '32816124500027') }

  before do
    user.add_to_organization(certified_company, verified: true).update!(dirigeant_verified_at: Time.zone.now)
    user.add_to_organization(current_company, current: true, verified: true)
    sign_in(user)
  end

  it 'names the certified company and asks for the certification of the current one' do
    get '/demandes/registre_wallet/nouveau?parcours=dirigeant'

    expect(response.parsed_body.at_css('#wallet_registry_refusal').text).to include("Votre certification de dirigeant porte sur #{certified_company.name}. Pour enregistrer #{current_company.name}")
    expect(response.parsed_body.at_css('form[action="/auth/proconnect_dirigeant"]')).to be_present
  end
end
