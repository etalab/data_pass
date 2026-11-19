RSpec.describe PageHeader do
  subject(:page_header) { described_class.new(signed_in:, subdomain:, definition:, provider_logo_requested:) }

  let(:signed_in) { false }
  let(:subdomain) { nil }
  let(:definition) { nil }
  let(:provider_logo_requested) { false }
  let(:wallet_registry) { AuthorizationDefinition.find('registre_wallet') }
  let(:api_entreprise) { AuthorizationDefinition.find('api_entreprise') }

  describe '#title' do
    it 'returns DataPass by default' do
      expect(page_header.title).to eq('DataPass')
    end

    context 'with a subdomain that has its own title' do
      let(:subdomain) { instance_double(Subdomain, title: 'API Particulier', tagline: nil) }

      it 'returns the subdomain title' do
        expect(page_header.title).to eq('API Particulier')
      end
    end
  end

  describe '#tagline' do
    it 'returns the public tagline for a signed out visitor' do
      expect(page_header.tagline).to eq('Habilitations et registre du portefeuille européen')
    end

    context 'when the visitor is signed in' do
      let(:signed_in) { true }

      it 'returns the default tagline' do
        expect(page_header.tagline).to eq('Habilitations juridiques')
      end
    end

    context 'when a signed in user is on a page of the wallet registry' do
      let(:signed_in) { true }
      let(:definition) { wallet_registry }

      it 'keeps the tagline of the wallet registry' do
        expect(page_header.tagline).to eq('Habilitations et registre du portefeuille européen')
      end
    end

    context 'with a subdomain that has its own tagline' do
      let(:subdomain) { instance_double(Subdomain, title: nil, tagline: 'Accès aux données fiscales') }

      it 'returns the subdomain tagline' do
        expect(page_header.tagline).to eq('Accès aux données fiscales')
      end
    end
  end

  describe '#menu_links' do
    it 'lists the home page and the European wallet page' do
      expect(page_header.menu_links).to eq([
        { label: 'Accueil', path: '/' },
        { label: 'Portefeuille européen', path: '/portefeuille-europeen' }
      ])
    end

    context 'when a signed out visitor is on a page of the wallet registry' do
      let(:definition) { wallet_registry }

      it 'lists no link, the page being the way in' do
        expect(page_header.menu_links).to eq([])
      end
    end

    context 'when the visitor is signed in' do
      let(:signed_in) { true }

      it 'lists no link' do
        expect(page_header.menu_links).to eq([])
      end
    end
  end

  describe '#tools_partial' do
    it 'renders the public tools for a signed out visitor' do
      expect(page_header.tools_partial).to eq('layouts/header/public_tools')
    end

    context 'when the visitor is signed in' do
      let(:signed_in) { true }

      it 'renders the tools of a signed in user' do
        expect(page_header.tools_partial).to eq('layouts/header/tools')
      end
    end

    context 'when a signed out visitor is on a page of the wallet registry' do
      let(:definition) { wallet_registry }

      it 'renders no tools' do
        expect(page_header.tools_partial).to be_nil
      end
    end

    context 'when a signed in user is on a page of the wallet registry' do
      let(:signed_in) { true }
      let(:definition) { wallet_registry }

      it 'renders the tools of a signed in user' do
        expect(page_header.tools_partial).to eq('layouts/header/tools')
      end
    end
  end

  describe '#provider_logo?' do
    let(:provider_logo_requested) { true }
    let(:definition) { api_entreprise }

    it 'shows the provider logo when the page asks for it' do
      expect(page_header).to be_provider_logo
    end

    context 'when the page does not ask for it' do
      let(:provider_logo_requested) { false }

      it { expect(page_header).not_to be_provider_logo }
    end

    context 'when the page belongs to the wallet registry' do
      let(:definition) { wallet_registry }

      it { expect(page_header).not_to be_provider_logo }
    end
  end
end
