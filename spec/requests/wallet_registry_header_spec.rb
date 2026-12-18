RSpec.describe 'Header tagline' do
  def tagline
    response.parsed_body.at_css('.fr-header__service-tagline').text.squish
  end

  before do
    allow(FeatureFlag).to receive(:enabled?).and_call_original
    allow(FeatureFlag).to receive(:enabled?).with(:registre_wallet).and_return(registry_open)
    sign_in(create(:user))
    get '/formulaires/api-entreprise/demande/nouveau'
  end

  context 'when the wallet registry is open' do
    let(:registry_open) { true }

    it 'shows the tagline of the wallet registry on every page' do
      expect(tagline).to eq('Habilitations et registre du portefeuille européen')
    end
  end

  context 'when the wallet registry is not open yet' do
    let(:registry_open) { false }

    it 'keeps the usual tagline' do
      expect(tagline).to eq('Habilitations juridiques')
    end
  end
end
