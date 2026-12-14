RSpec.describe Molecules::PublicRegistry::LegalBasisComponent, type: :component do
  subject(:page_content) { render_inline(described_class.new(text:)) }

  let(:text) { 'Code de l’action sociale et des familles, article L. 123-5' }

  it 'lets long words and web addresses wrap anywhere' do
    expect(page_content).to have_css('div.r-legal-basis.r-code')
  end

  it 'renders a short legal basis in full, without button' do
    expect(page_content).to have_css('.r-legal-basis p', exact_text: 'Code de l’action sociale et des familles, article L. 123-5')
    expect(page_content).to have_no_button
    expect(page_content).to have_no_css('.fr-collapse')
  end

  context 'with paragraphs, line breaks and indented lines' do
    let(:text) { "Premier paragraphe\n\n    Deuxième paragraphe\n\tsuite à la ligne" }

    it 'renders one paragraph per block and keeps line breaks, without leading spaces' do
      paragraphs = page_content.css('.r-legal-basis p')

      expect(paragraphs.map(&:text)).to eq(['Premier paragraphe', 'Deuxième paragraphesuite à la ligne'])
      expect(paragraphs.last.inner_html).to eq('Deuxième paragraphe<br>suite à la ligne')
    end
  end

  context 'with web addresses' do
    let(:text) { 'Voir https://www.legifrance.gouv.fr/loda/id/JORFTEXT000037742201?a=1&b=2. Et https://eur-lex.europa.eu' }

    it 'links them in a new window with a title, leaving the final punctuation out' do
      expect(page_content).to have_link('https://www.legifrance.gouv.fr/loda/id/JORFTEXT000037742201?a=1&b=2', href: 'https://www.legifrance.gouv.fr/loda/id/JORFTEXT000037742201?a=1&b=2')
      link = page_content.at_css('a[href^="https://www.legifrance"]')

      expect(link.attributes.slice('target', 'rel', 'title').transform_values(&:value)).to eq('target' => '_blank', 'rel' => 'noopener noreferrer', 'title' => 'https://www.legifrance.gouv.fr/loda/id/JORFTEXT000037742201?a=1&b=2 - nouvelle fenêtre')
      expect(page_content).to have_css('a[href="https://eur-lex.europa.eu"][title="https://eur-lex.europa.eu - nouvelle fenêtre"]')
      expect(page_content.at_css('p').text).to include('b=2. Et')
    end
  end

  context 'with HTML in the text' do
    let(:text) { '<script>alert(1)</script> <b>gras</b> javascript:alert(1)' }

    it 'escapes it before formatting' do
      expect(page_content).to have_no_css('script')
      expect(page_content).to have_no_css('b')
      expect(page_content).to have_no_link
      expect(page_content).to have_text('<script>alert(1)</script> <b>gras</b>')
    end
  end

  context 'when blank' do
    let(:text) { "  \n " }

    it 'shows « Non renseigné » in grey' do
      expect(page_content).to have_css('span.fr-text-mention--grey', exact_text: 'Non renseigné')
      expect(page_content).to have_no_css('.r-legal-basis')
    end
  end

  context 'with a long legal basis cut after a word' do
    let(:text) { ('abcd ' * 200).strip }

    it 'shows the beginning followed by an ellipsis stuck to the last word, hidden from screen readers' do
      head = page_content.at_css('.r-legal-basis > p')

      expect(head.text).to eq("#{('abcd ' * 80).strip}…")
      expect(head.at_css('span.r-legal-basis__ellipsis[aria-hidden="true"]').text).to eq('…')
    end

    it 'places a DSFR tertiary button controlling the collapsed rest right after the beginning' do
      button = page_content.at_css('.r-legal-basis > p + button')
      collapse = page_content.at_css('.r-legal-basis > button + div.fr-collapse')

      expect(button[:class].split).to include('fr-btn', 'fr-btn--tertiary-no-outline', 'fr-btn--sm', 'fr-btn--icon-right', 'fr-icon-arrow-down-s-line')
      expect(button.attributes.slice('type', 'aria-expanded').transform_values(&:value)).to eq('type' => 'button', 'aria-expanded' => 'false')
      expect(button['aria-controls']).to eq(collapse[:id])
      expect(collapse.text.strip).to eq(('abcd ' * 120).strip)
    end

    it 'labels the button for both states and completes it for screen readers' do
      expect(page_content).to have_css('button span.r-legal-basis__show', exact_text: 'Afficher la suite')
      expect(page_content).to have_css('button span.r-legal-basis__hide', exact_text: 'Masquer la suite')
      expect(page_content.at_css('button span.fr-sr-only').text).to eq(' du fondement juridique')
    end
  end

  context 'with a long legal basis cut after a punctuation mark' do
    let(:text) { "#{'a' * 300}; #{'b' * 100}: #{'c' * 700}" }

    it 'puts a non-breaking space before the ellipsis' do
      expect(page_content.at_css('span.r-legal-basis__ellipsis[aria-hidden="true"]').text).to eq(' …')
      expect(page_content.at_css('.r-legal-basis > p').text).to end_with(': …')
    end
  end
end
