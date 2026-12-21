RSpec.describe Molecules::WalletRegistry::IdentityCheckFormComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(point:, check:, authorization_request:, focus: focus_requested)) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, organization:, applicant: create(:user, current_organization: organization)) }
  let(:point) { WalletRegistry::IdentityVerification.new(authorization_request).points.find { |identity_point| identity_point.key == :website } }
  let(:check) { WalletRegistry::IdentityCheck.new(point: 'website') }
  let(:focus_requested) { false }

  it 'asks whether the point is conforming, with the consequence of each choice' do
    expect(rendered).to have_css('fieldset legend', text: 'Ce point est-il conforme ?')
    expect(rendered).to have_css('.fr-radio-rich label .fr-hint-text', text: 'Le point compte pour l’inscription.')
    expect(rendered).to have_css('.fr-radio-rich label .fr-hint-text', text: 'Vous devrez rejeter la demande.')
    expect(rendered).to have_no_css('input[type="radio"][checked]')
  end

  it 'sends the fingerprint of the value the verifier looked at' do
    expect(rendered.at_css('input[name="identity_check[fingerprint]"]')['value']).to eq(point.fingerprint)
  end

  context 'when the check was refused for a missing reason' do
    let(:check) { WalletRegistry::IdentityCheck.new(authorization_request:, point: 'website', result: 'non_conforming', fingerprint: point.fingerprint).tap(&:validate) }
    let(:focus_requested) { true }

    it 'checks the refused choice and puts the focus on the reason' do
      expect(rendered).to have_css('input[type="radio"][value="non_conforming"][checked]')
      expect(rendered).to have_css('textarea[autofocus]')
      expect(rendered).to have_no_css('input[type="radio"][autofocus]')
    end
  end

  context 'without focus requested' do
    it 'leaves the focus alone' do
      expect(rendered).to have_no_css('[autofocus]')
    end
  end
end
