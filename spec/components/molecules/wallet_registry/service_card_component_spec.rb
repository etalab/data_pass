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
    expect(rendered).to have_css('[data-wallet-service-target="nameProof"]:not([hidden])')
    expect(rendered).to have_css('[data-wallet-service-target="sireneMatch"][hidden]', visible: :all)
  end

  it 'labels the proof upload with its hint, inside the label' do
    expect(rendered).to have_css('.fr-upload-group > label.fr-label .fr-hint-text', text: 'Joignez un document')
    expect(rendered.at_css('.fr-upload-group > label.fr-label').text).not_to include('</span>')
  end

  context 'when the name is the legal name read in Sirene' do
    let(:service_name) { 'Commune de Clamart' }

    it 'says where Sirene knows the name, without asking for a proof' do
      expect(rendered).to have_css('[data-wallet-service-target="sireneMatch"]:not([hidden])')
      expect(rendered).to have_css('[data-wallet-service-target="nameProof"][hidden]', visible: :all)
    end
  end

  context 'with a name over 50 characters' do
    let(:service_name) { 'a' * 51 }

    it 'marks the counter as over the limit' do
      expect(rendered).to have_css('.wx-count.is-over')
    end
  end

  it 'gives the Sirene names to the browser, normalized' do
    names = JSON.parse(rendered.at_css('[data-controller="wallet-service"]')['data-wallet-service-sirene-names-value'])

    expect(names['denomination']).to eq(['communedeclamart'])
  end
end
