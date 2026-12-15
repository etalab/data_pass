RSpec.describe Atoms::WalletRegistry::StepActionButtonComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request:, command: 'add_use', label: 'Ajouter une utilisation prévue', id: 'wallet-add-intended-use', class: 'fr-btn')) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet) }

  it 'submits the whole form to the step action, without the browser validation' do
    action = "/formulaires/registre-wallet/demande/#{authorization_request.id}/utilisations-prevues"

    expect(rendered).to have_css("button#wallet-add-intended-use.fr-btn[type='submit'][name='wallet_command'][value='add_use'][formaction='#{action}'][formnovalidate]", text: 'Ajouter une utilisation prévue')
  end
end
