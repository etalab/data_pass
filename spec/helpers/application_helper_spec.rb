require 'rails_helper'

RSpec.describe ApplicationHelper do
  describe '#linkify_urls' do
    it 'returns empty string for blank text' do
      expect(helper.linkify_urls(nil)).to eq('')
      expect(helper.linkify_urls('')).to eq('')
      expect(helper.linkify_urls('   ')).to eq('')
    end

    it 'returns text unchanged when there is no URL' do
      text = 'Bonjour, ceci est un message sans lien.'
      expect(helper.linkify_urls(text)).to eq(text)
    end

    it 'wraps a single http URL in an anchor tag' do
      text = 'Consultez http://example.com pour plus d\'infos.'
      result = helper.linkify_urls(text)
      expect(result).to include('href="http://example.com"')
      expect(result).to include('target="_blank"')
      expect(result).to include('rel="noopener noreferrer"')
      expect(result).to include('Consultez ')
      expect(result).to include(' pour plus ')
    end

    it 'wraps a single https URL in an anchor tag' do
      text = 'Voir https://example.com/path'
      result = helper.linkify_urls(text)
      expect(result).to include('href="https://example.com/path"')
      expect(result).to include('target="_blank"')
      expect(result).to include('rel="noopener noreferrer"')
    end

    it 'linkifies multiple URLs' do
      text = 'Lien 1: https://a.com et lien 2: https://b.com'
      result = helper.linkify_urls(text)
      expect(result).to include('href="https://a.com"')
      expect(result).to include('href="https://b.com"')
    end

    it 'strips trailing punctuation from the href but preserves it as text' do
      expect(helper.linkify_urls('Voir https://example.com.')).to include('href="https://example.com"')
      expect(helper.linkify_urls('Voir https://example.com.')).to include('</a>.')
      expect(helper.linkify_urls('Super, https://example.com/path,')).to include('href="https://example.com/path"')
      expect(helper.linkify_urls('Super, https://example.com/path,')).to include('</a>,')
    end

    it 'escapes HTML to prevent XSS' do
      text = 'Cliquez <script>alert(1)</script> https://safe.com'
      result = helper.linkify_urls(text)
      expect(result).not_to include('<script>')
      expect(result).to include('&lt;script&gt;')
      expect(result).to include('https://safe.com')
    end

    it 'prevents attribute breakout when URL contains a quote' do
      text = 'Voir https://evil.com" onclick="alert(1)'
      result = helper.linkify_urls(text)
      anchor = Nokogiri::HTML(result).at_css('a')
      expect(anchor['onclick']).to be_nil
      expect(anchor['href']).to include('https://evil.com')
    end

    it 'marks output as html_safe' do
      result = helper.linkify_urls('https://example.com')
      expect(result).to be_html_safe
    end
  end

  describe '#displays_provider_logo?' do
    let(:displayed_definition) { AuthorizationDefinition.find('api_entreprise') }

    before do
      without_partial_double_verification { allow(helper).to receive(:displayed_definition).and_return(displayed_definition) }
      assign(:display_provider_logo_in_header, true)
    end

    it 'shows the provider logo when the page asks for it' do
      expect(helper).to be_displays_provider_logo
    end

    context 'when the page does not ask for it' do
      before { assign(:display_provider_logo_in_header, nil) }

      it { expect(helper).not_to be_displays_provider_logo }
    end

    context 'when the page belongs to the wallet registry' do
      let(:displayed_definition) { AuthorizationDefinition.find('registre_wallet') }

      it { expect(helper).not_to be_displays_provider_logo }
    end
  end
end
