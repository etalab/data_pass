RSpec.describe Molecules::WalletRegistry::RegistrationDecisionComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(verification:)) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted) }
  let(:verification) { WalletRegistry::RequestVerification.new(authorization_request) }
  let(:verifier) { create(:user, :wallet_verifier) }

  def check(point, result, reason = nil)
    create(:wallet_identity_check, authorization_request:, user: verifier, point:, result:, reason:)
  end

  context 'when the decisions of the verifier are not open' do
    before { WalletRegistry::IdentityCheck::POINTS.each { |point| check(point, 'conforming') } }

    it 'tells that the decisions are not open yet' do
      expect(rendered.text).to include('Les décisions du vérificateur ne sont pas encore ouvertes')
    end

    it 'offers no registration button' do
      expect(rendered).to have_no_button('Inscrire l’organisation')
    end
  end

  context 'when points remain' do
    before do
      Setting.set(:wallet_registry_verifier_decisions_open, 'true')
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
    before do
      Setting.set(:wallet_registry_verifier_decisions_open, 'true')
      WalletRegistry::IdentityCheck::POINTS.each { |point| check(point, 'conforming') }
    end

    it 'opens the confirmation window' do
      expect(rendered).to have_css("button[aria-controls='wallet-registration-modal']:not([disabled])", text: 'Inscrire l’organisation')
    end

    it 'warns that the registration is final and that the applicant gets an email' do
      expect(rendered.at_css('dialog#wallet-registration-modal').text.squish).to include('L’inscription est définitive', 'Le demandeur reçoit un courriel')
    end

    it 'recalls the SIREN, the SIRET and that the 8 points are conforming' do
      expect(rendered.at_css('dialog#wallet-registration-modal').text.squish).to include("SIREN #{authorization_request.organization.siret.first(9)}", "SIRET #{authorization_request.organization.siret}", 'Les 8 points d’identité sont conformes')
    end

    it 'offers a preview of the email sent to the applicant' do
      expect(rendered.at_css('dialog#wallet-registration-modal .fr-accordion').text.squish).to include('Voir un aperçu de l’email', authorization_request.applicant.name_in_reading_order)
    end

    it 'shows the email as readable text, without its transfer encoding' do
      preview = rendered.at_css('dialog#wallet-registration-modal .fr-accordion').text

      expect(preview).to include('est inscrite au registre des parties utilisatrices du portefeuille européen')
      expect(preview).not_to match(/Content-Type|mimepart|=C3=|=E2=80/)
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
