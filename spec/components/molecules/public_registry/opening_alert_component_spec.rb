RSpec.describe Molecules::PublicRegistry::OpeningAlertComponent, type: :component do
  subject(:page_content) { render_inline(described_class.new(wallet_page_url: '/portefeuille-europeen')) }

  it 'renders an information alert with a level 2 title saying the registry is not open yet' do
    expect(page_content).to have_css('div.fr-alert.fr-alert--info h2.fr-alert__title', exact_text: 'Le registre du portefeuille européen n’est pas encore ouvert')
  end

  it 'says what the page will show and links to the European wallet page' do
    expect(page_content).to have_css('div.fr-alert p', text: 'Dès l’ouverture, vous pourrez retrouver les parties utilisatrices enregistrées sur cette page.')
    expect(page_content).to have_link('Découvrir le registre du portefeuille européen', href: '/portefeuille-europeen', class: 'fr-link')
  end

  it 'gives no date' do
    expect(page_content.text).not_to match(/\d{4}|décembre/)
  end
end
