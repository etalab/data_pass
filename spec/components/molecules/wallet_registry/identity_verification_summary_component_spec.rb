RSpec.describe Molecules::WalletRegistry::IdentityVerificationSummaryComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(verification:, decisions_open:)) }

  let(:decisions_open) { true }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted) }
  let(:verification) { WalletRegistry::RequestVerification.new(authorization_request) }
  let(:verifier) { create(:user, :wallet_verifier) }

  def check(point, result, reason = nil)
    create(:wallet_identity_check, authorization_request:, user: verifier, point:, result:, reason:)
  end

  it 'counts the points to verify' do
    expect(rendered).to have_css('.fr-alert--info', text: '0 conforme, 0 non conforme, 8 à vérifier')
  end

  context 'when the decisions of the verifier are not open' do
    let(:decisions_open) { false }

    it 'points to the non conforming step but not to the decision' do
      check('website', 'non_conforming', 'Site d’hameçonnage')

      expect(rendered).to have_link('Site internet', href: /etape=website/)
      expect(rendered).to have_no_link('Passez à la décision')
      expect(rendered.text).not_to include('rejeter')
    end

    it 'does not offer to register when every point is conforming' do
      WalletRegistry::IdentityCheck::POINTS.each { |point| check(point, 'conforming') }

      expect(rendered.text).to include('Tous les points sont conformes.')
      expect(rendered).to have_no_link('Passez à la décision')
    end
  end

  context 'with a non conforming point' do
    before do
      check('legal_name', 'conforming')
      check('website', 'non_conforming', 'Site d’hameçonnage')
    end

    it 'warns that the request will have to be rejected' do
      expect(rendered).to have_css('.fr-alert--warning', text: '1 conforme, 1 non conforme, 6 à vérifier')
      expect(rendered).to have_link('Site internet', href: /etape=website/)
      expect(rendered).to have_link('Passez à la décision', href: /etape=decision/)
      expect(rendered.text).to include('pour rejeter la demande.')
    end
  end

  context 'when every point is conforming' do
    before { WalletRegistry::IdentityCheck::POINTS.each { |point| check(point, 'conforming') } }

    it { expect(rendered).to have_css('.fr-alert--success', text: '8 conformes, 0 non conforme, 0 à vérifier') }

    it { expect(rendered).to have_link('Passez à la décision', href: /etape=decision/) }
  end
end
