RSpec.describe Molecules::WalletRegistry::RegistrationDecisionComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(verification:)) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted) }
  let(:verification) { WalletRegistry::IdentityVerification.new(authorization_request) }
  let(:verifier) { create(:user, :wallet_verifier) }

  def check(point, result, reason = nil)
    create(:wallet_identity_check, authorization_request:, user: verifier, point:, result:, reason:)
  end

  context 'when points remain' do
    before do
      (WalletRegistry::IdentityCheck::POINTS - %w[website address]).each { |point| check(point, 'conforming') }
      check('website', 'non_conforming', 'Site injoignable')
    end

    it 'disables the registration button' do
      expect(rendered).to have_button('Inscrire l’organisation', disabled: true)
    end

    it 'names the remaining points next to the button' do
      described_by = rendered.at_css('button[disabled]')['aria-describedby']

      expect(rendered.at_css("##{described_by}").text.squish).to include('Adresse d’établissement : à vérifier', 'Site internet : non conforme')
    end

    it 'offers no confirmation window' do
      expect(rendered).to have_no_css('dialog')
    end
  end

  context 'when every point is conforming' do
    before { WalletRegistry::IdentityCheck::POINTS.each { |point| check(point, 'conforming') } }

    it 'opens the confirmation window' do
      expect(rendered).to have_css("button[aria-controls='wallet-registration-modal']:not([disabled])", text: 'Inscrire l’organisation')
    end

    it 'warns that the registration is final and that the applicant gets an email' do
      expect(rendered.at_css('dialog#wallet-registration-modal').text.squish).to include('L’inscription est définitive', 'Le demandeur reçoit un courriel')
    end

    it 'posts the registration' do
      expect(rendered).to have_css("dialog form[action='/verification/registre-wallet/#{authorization_request.id}/inscription'][method='post']")
    end
  end

  context 'when a decision was made' do
    before do
      WalletRegistry::IdentityCheck::POINTS.each { |point| check(point, 'conforming') }
      authorization_request.update!(state: 'validated')
    end

    it 'renders nothing' do
      expect(rendered.to_html).to be_blank
    end
  end
end
