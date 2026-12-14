RSpec.describe Molecules::WalletRegistry::PanelComponent, type: :component do
  it 'titles the panel above its content' do
    render_inline(described_class.new(title: 'Ce que le registre publie')) { 'Politique de confidentialité' }

    expect(page).to have_css('.wx-panel > .wx-panel-title h3.fr-h5', text: 'Ce que le registre publie')
    expect(page).to have_css('.wx-panel', text: 'Politique de confidentialité')
  end

  it 'renders the content alone without a title' do
    render_inline(described_class.new) { 'Je déclare' }

    expect(page).to have_css('.wx-panel', text: 'Je déclare')
    expect(page).to have_no_css('.wx-panel-title')
  end
end
