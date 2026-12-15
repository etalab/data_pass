RSpec.describe Atoms::WalletRegistry::StepActionButtonComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(url: '/formulaires/registre-wallet/demande/1/utilisations-prevues', verb: :post, label: 'Ajouter une utilisation prévue', id: 'wallet-add-intended-use', class: 'fr-btn')) }

  it 'submits the whole form to its route with its own verb, without the browser validation' do
    expect(rendered).to have_css("button#wallet-add-intended-use.fr-btn[type='submit'][name='_method'][value='post'][formaction='/formulaires/registre-wallet/demande/1/utilisations-prevues'][formnovalidate]", text: 'Ajouter une utilisation prévue')
  end
end
