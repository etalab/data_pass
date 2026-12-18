require 'rails_helper'

RSpec.describe Organisms::HeaderComponent, type: :component do
  subject(:rendered) do
    with_controller_class(PagesController) do
      render_inline(described_class.new(signed_in:, subdomain:, definition:, provider_logo_requested:))
    end
  end

  let(:signed_in) { false }
  let(:subdomain) { nil }
  let(:definition) { nil }
  let(:provider_logo_requested) { false }
  let(:wallet_registry) { AuthorizationDefinition.find('registre_wallet') }

  def tagline
    rendered.at_css('.fr-header__service-tagline').text.squish
  end

  def menu_links
    rendered.css('.fr-nav__link').map { |link| [link.text.squish, link['href']] }
  end

  describe 'title' do
    it 'shows DataPass by default' do
      expect(rendered).to have_css('.fr-header__service-title', text: 'DataPass')
    end

    context 'with a subdomain that has its own title' do
      let(:subdomain) { instance_double(Subdomain, title: 'API Particulier', tagline: nil) }

      it 'shows the subdomain title' do
        expect(rendered).to have_css('.fr-header__service-title', text: 'API Particulier')
      end
    end
  end

  describe 'tagline' do
    it 'shows the public tagline to a signed out visitor' do
      expect(tagline).to eq('Habilitations et registre du portefeuille européen')
    end

    context 'when the visitor is signed in and the wallet registry is open' do
      let(:signed_in) { true }

      before { allow(FeatureFlag).to receive(:enabled?).with(:registre_wallet).and_return(true) }

      it 'shows the tagline of the wallet registry' do
        expect(tagline).to eq('Habilitations et registre du portefeuille européen')
      end
    end

    context 'when the visitor is signed in and the wallet registry is not open yet' do
      let(:signed_in) { true }

      before { allow(FeatureFlag).to receive(:enabled?).with(:registre_wallet).and_return(false) }

      it 'shows the default tagline' do
        expect(tagline).to eq('Habilitations juridiques')
      end
    end

    context 'with a subdomain that has its own tagline' do
      let(:subdomain) { instance_double(Subdomain, title: nil, tagline: 'Accès aux données fiscales') }

      it 'shows the subdomain tagline' do
        expect(tagline).to eq('Accès aux données fiscales')
      end
    end
  end

  describe 'menu and tools' do
    it 'offers the home page, the European wallet page and the sign in to a signed out visitor' do
      expect(menu_links).to eq([%w[Accueil /], ['Portefeuille européen', '/portefeuille-europeen']])
      expect(rendered).to have_link('Se connecter', href: '/connexion')
    end

    context 'when a signed out visitor is on a page of the wallet registry' do
      let(:definition) { wallet_registry }

      it 'shows neither menu nor tools, the page being the way in' do
        expect(menu_links).to be_empty
        expect(rendered).to have_no_css('.fr-header__tools-links')
      end
    end

    context 'when the visitor is signed in' do
      let(:signed_in) { true }

      it 'shows no public link and the tools of a signed in user' do
        expect(menu_links).to be_empty
        expect(rendered).to have_no_link('Se connecter')
        expect(rendered).to have_css('.fr-header__tools-links .fr-links-group')
      end
    end
  end

  describe 'provider logo' do
    let(:definition) { AuthorizationDefinition.find('api_entreprise') }
    let(:provider_logo_requested) { true }

    before { create(:data_provider, :dinum) }

    it 'shows the provider logo when the page asks for it' do
      expect(rendered).to have_css('img.header__logo')
    end

    context 'when the page does not ask for it' do
      let(:provider_logo_requested) { false }

      it { expect(rendered).to have_no_css('img.header__logo') }
    end

    context 'when the page belongs to the wallet registry' do
      let(:definition) { wallet_registry }

      it { expect(rendered).to have_no_css('img.header__logo') }
    end
  end
end
