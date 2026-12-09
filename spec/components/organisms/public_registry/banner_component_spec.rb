RSpec.describe Organisms::PublicRegistry::BannerComponent, type: :component do
  subject(:page_content) { render_inline(described_class.new(**params)) }

  let(:params) { { lead: 'Consultez les habilitations accordées par DataPass.', url: '/registre-public' } }

  it 'renders a full width light blue section with its content in a DSFR container' do
    expect(page_content).to have_css('section.fr-background-alt--blue-france > div.fr-container')
  end

  it 'renders the title, the lead, the large search bar and its help text in this order' do
    children = page_content.css('section > div.fr-container > *').map { |node| [node.name, node[:class]] }

    expect(children).to eq([['h1', nil], ['p', 'fr-text--lead'], ['form', nil]])
    expect(page_content).to have_css('h1', exact_text: 'Registre public')
    expect(page_content).to have_css('p.fr-text--lead', exact_text: 'Consultez les habilitations accordées par DataPass.')
    expect(page_content).to have_css('form[action="/registre-public"] div.fr-search-bar.fr-search-bar--lg')
    expect(page_content).to have_css('form p#public-registry-search-hint')
  end

  it 'keeps the default DSFR text colours' do
    expect(page_content).to have_no_css('[class*="fr-text-title"], [class*="fr-text-action"], [class*="fr-text-label"]')
  end

  context 'with a query and selected origins' do
    let(:params) { super().merge(query: 'clamart', origins: ['datapass']) }

    it 'passes them to the search bar' do
      expect(page_content).to have_field('q', with: 'clamart')
      expect(page_content).to have_css('input[type="hidden"][name="origine"][value="datapass"]', visible: :hidden)
    end
  end
end
