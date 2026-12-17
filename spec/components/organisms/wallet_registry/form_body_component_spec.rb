RSpec.describe Organisms::WalletRegistry::FormBodyComponent, type: :component do
  subject(:rendered) do
    render_inline(described_class.new(authorization_request:, form:, current_step: 'wallet_organization', wizard_step:, autosave:)) { 'Contenu de l’étape' }
  end

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, organization:) }
  let(:form) { AuthorizationRequestFormBuilder.new(:authorization_request_registre_wallet, authorization_request, vc_test_controller.view_context, {}) }
  let(:wizard_step) { true }
  let(:autosave) { true }

  it 'renders the step content' do
    expect(rendered).to have_text('Contenu de l’étape')
  end

  it 'situates the step within the form' do
    expect(rendered).to have_css('.wx-kicker .fr-sr-only', text: 'Étape 1 sur 4')
  end

  it 'saves the draft automatically once it exists' do
    expect(rendered).to have_css('.wx-body[data-controller="autosave field-format"][data-autosave-url-value]')
  end

  it 'tells where to say that the draft could not be saved' do
    expect(rendered).to have_css('.wx-body[data-autosave-status-id-value="wallet-saved-at"][data-autosave-failure-message-value*="n’a pas pu être enregistré"]')
  end

  it 'gives the field format check the formats the model validates, with their messages' do
    rules = JSON.parse(rendered.at_css('.wx-body')['data-field-format-rules-value'])
    accepts = ->(kind, value) { Regexp.new(rules[kind]['pattern']).match?(value) }

    expect([accepts.call('https_url', 'https://www.clamart.fr'), accepts.call('https_url', 'http://www.clamart.fr')]).to eq([true, false])
    expect([accepts.call('email', 'contact@clamart.fr'), accepts.call('email', 'contact@clamart')]).to eq([true, false])
    expect([accepts.call('french_phone', '+689 40 12 34'), accepts.call('french_phone', '12 34')]).to eq([true, false])
    expect(rules['french_phone']['message']).to be_present
  end

  context 'when the applicant may not save the request' do
    let(:autosave) { false }

    it 'only checks the field formats' do
      expect(rendered).to have_css('.wx-body[data-controller="field-format"]')
    end
  end

  context 'with a draft not saved yet' do
    let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:) }

    it 'only checks the field formats' do
      expect(rendered).to have_css('.wx-body[data-controller="field-format"]')
    end
  end

  context 'with errors' do
    before { authorization_request.errors.add(:wallet_privacy_policy_url, :blank) }

    it 'lists them in the error summary, which replaces the error flash' do
      expect(rendered).to have_css('#form-error-summary')
    end
  end

  it 'shows the flash messages' do
    expect(rendered).to have_css('#flash-alerts')
  end

  context 'with a submitted request, whose page already shows the flash messages above its tabs' do
    let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, organization:) }

    it 'does not show them a second time' do
      expect(rendered).to have_no_css('#flash-alerts')
    end
  end

  context 'when on the summary' do
    let(:wizard_step) { false }

    it 'leaves out the step head' do
      expect(rendered).to have_no_css('.wx-kicker')
    end

    it 'does not save the draft on its own' do
      expect(rendered).to have_css('.wx-body[data-controller="field-format"]')
    end
  end
end
