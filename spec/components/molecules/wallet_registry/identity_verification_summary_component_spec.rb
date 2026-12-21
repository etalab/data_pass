RSpec.describe Molecules::WalletRegistry::IdentityVerificationSummaryComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(verification:)) }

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
    before { check('website', 'non_conforming', 'Site d’hameçonnage') }

    it 'points to the non conforming step but not to the decision' do
      expect(rendered).to have_link('Site internet', href: /etape=website/)
      expect(rendered).to have_no_link('Passez à la décision')
      expect(rendered.text).not_to include('rejeter')
    end
  end

  context 'with a non conforming point' do
    before do
      Setting.set(:wallet_registry_verifier_decisions_open, 'true')
      check('legal_name', 'conforming')
      check('website', 'non_conforming', 'Site d’hameçonnage')
    end

    it 'warns that the request will have to be rejected' do
      expect(rendered).to have_css('.fr-alert--warning', text: '1 conforme, 1 non conforme, 6 à vérifier')
      expect(rendered).to have_link('Site internet', href: /etape=website/)
      expect(rendered).to have_link('Passez à la décision', href: /etape=decision/)
    end
  end

  context 'when every point is conforming' do
    before do
      Setting.set(:wallet_registry_verifier_decisions_open, 'true')
      WalletRegistry::IdentityCheck::POINTS.each { |point| check(point, 'conforming') }
    end

    it { expect(rendered).to have_css('.fr-alert--success', text: '8 conformes, 0 non conforme, 0 à vérifier') }
  end
end
