RSpec.describe FlashAlertComponent, type: :component do
  let(:link) { { 'label' => 'Répondre au questionnaire', 'url' => 'https://example.com/questionnaire' } }

  before do
    render_inline(described_class.new(type: :error, data: { 'title' => 'Erreur', 'link' => link }))
  end

  it 'opens the link in a new tab by default' do
    expect(page).to have_css('a[target="_blank"][title$="nouvelle fenêtre"]', text: 'Répondre au questionnaire')
  end

  context 'when the link opens in the same tab' do
    let(:link) { { 'label' => 'Se déconnecter de ProConnect', 'url' => '/auth/proconnect/logout', 'same_tab' => true } }

    it 'renders a plain link that bypasses Turbo, which cannot follow a redirection to another host' do
      expect(page).to have_css('a[href="/auth/proconnect/logout"][data-turbo="false"]:not([target]):not([title])', text: 'Se déconnecter de ProConnect')
    end
  end
end
