RSpec.describe Molecules::WalletRegistry::IdentityStatusComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request:, can_retry:)) { 'Carte d’identité' } }

  let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:) }
  let(:organization) { create(:organization, siret:) }
  let(:can_retry) { true }

  context 'with an identity read in Sirene' do
    let(:siret) { '21920023500014' }

    it 'shows the identity in a panel, with the way to correct it at the INSEE' do
      expect(rendered).to have_css('.wx-panel', text: 'Carte d’identité')
      expect(rendered).to have_css('.wx-panel p.fr-text-mention--grey', text: 'INSEE')
    end

    it 'asks for no retry' do
      expect(rendered).to have_no_css('#wallet-identity-retry')
    end
  end

  context 'when Sirene did not answer' do
    let(:siret) { '21920023500022' }
    let(:organization) { create(:organization, siret:).tap { |org| org.update!(insee_payload: nil, insee_consecutive_failures: 1) } }

    it 'warns above the panel, with the retry button' do
      expect(rendered).to have_css('#wallet-identity-retry.fr-alert--warning button#wallet-identity-refresh')
    end

    it 'titles the panel and gives no INSEE correction hint' do
      expect(rendered).to have_css('.wx-panel-title h3')
      expect(rendered).to have_no_css('.wx-panel p.fr-text-mention--grey')
    end

    context 'when the applicant cannot retry' do
      let(:can_retry) { false }

      it 'warns without the retry button' do
        expect(rendered).to have_css('#wallet-identity-retry')
        expect(rendered).to have_no_button
      end
    end
  end

  context 'when the establishment is not diffusible and Sirene gives its address' do
    let(:siret) { '12345678900023' }

    it 'says the address will not be published' do
      expect(rendered).to have_css('#wallet-non-diffusible.fr-notice--info')
      expect(rendered).to have_no_css('#wallet-identity-retry')
    end
  end

  context 'when the establishment is not diffusible and Sirene withholds its address' do
    let(:siret) { '12345678900015' }

    it 'warns that the address is missing, instead of the not published notice' do
      expect(rendered).to have_css('#wallet-identity-retry')
      expect(rendered).to have_no_css('#wallet-non-diffusible')
    end
  end
end
