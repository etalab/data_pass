RSpec.describe Molecules::WalletRegistry::ServiceCardComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request:, form:)) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:, wallet_service_name: service_name) }
  let(:form) { AuthorizationRequestFormBuilder.new(:authorization_request_registre_wallet, authorization_request, vc_test_controller.view_context, {}) }
  let(:service_name) { 'Vélocité Libre-service' }

  it 'looks like the other panels of the request, with their background and padding' do
    expect(rendered).to have_css('.wx-panel.fr-background-default--grey.fr-px-2w.fr-py-5v.fr-p-md-4w.fr-mb-3w')
  end

  it 'previews the service as the wallet will show it' do
    expect(rendered).to have_css('.wx-wallet [data-wallet-service-target="previewName"]', text: 'Vélocité Libre-service')
    expect(rendered).to have_css('.wx-avatar', text: 'V')
  end

  it 'asks for a proof when the name is not in Sirene' do
    expect(rendered).to have_css('[data-wallet-service-name-proof]:not([hidden])')
    expect(rendered).to have_css('[data-wallet-service-sirene-match][hidden]', visible: :all)
  end

  it 'announces the proof field, which appears above the focused field' do
    expect(rendered).to have_css('[aria-live="polite"] .fr-sr-only', text: 'joignez un justificatif', visible: :all)
  end

  it 'marks the proof upload as required without making it invalid before any submission' do
    expect(rendered).to have_css('input[type="file"][aria-required="true"]:not([required])')
  end

  it 'labels the proof upload with its hint, inside the label' do
    expect(rendered).to have_css('.fr-upload-group > label.fr-label .fr-hint-text', text: 'Joignez un document')
    expect(rendered.at_css('.fr-upload-group > label.fr-label').text).not_to include('</span>')
  end

  context 'when the name is the legal name read in Sirene' do
    let(:service_name) { 'Commune de Clamart' }

    it 'says where Sirene knows the name, without asking for a proof' do
      expect(rendered).to have_css('[data-wallet-service-sirene-match]:not([hidden])')
      expect(rendered).to have_css('[data-wallet-service-name-proof][hidden]', visible: :all)
      expect(rendered).to have_no_css('.fr-sr-only', text: 'joignez un justificatif', visible: :all)
    end
  end

  context 'with a name over 50 characters' do
    let(:service_name) { 'a' * 51 }

    it 'marks the counter as over the limit' do
      expect(rendered).to have_css('.wx-count.is-over')
    end
  end

  it 'keeps the Sirene names on the server' do
    expect(rendered.at_css('[data-controller="wallet-service"]').attributes.keys).not_to include('data-wallet-service-sirene-names-value')
  end
end
