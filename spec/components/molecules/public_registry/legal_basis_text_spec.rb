RSpec.describe Molecules::PublicRegistry::LegalBasisText do
  subject(:legal_basis) { described_class.new(raw) }

  describe 'normalization' do
    let(:raw) { "  Premier paragraphe\r\n\t\tsuite  avec   espaces\n\n\n\n    Second paragraphe  " }

    it 'removes leading spaces and tabs, collapses spaces and keeps at most one blank line' do
      expect(legal_basis.text).to eq("Premier paragraphe\nsuite avec espaces\n\nSecond paragraphe")
    end
  end

  describe 'when to fold' do
    context 'with 600 characters or less' do
      let(:raw) { "#{'a' * 199}\n#{'b' * 400}" }

      it 'does not fold' do
        expect(legal_basis).not_to be_folded
      end
    end

    context 'with more than 600 characters and a hidden rest of 400 characters' do
      let(:raw) { "#{'a' * 200}\n#{'b' * 400}" }

      it 'folds' do
        expect(legal_basis).to be_folded
      end
    end

    context 'with more than 600 characters and a hidden rest of 399 characters' do
      let(:raw) { "#{'a' * 250}\n#{'b' * 399}" }

      it 'does not fold' do
        expect(legal_basis).not_to be_folded
      end
    end

    context 'when the rest would reach 400 characters only by counting a paragraph break as two' do
      let(:raw) { "#{'a' * 250}\n#{'b' * 360}\n\n#{'b' * 38}" }

      it 'counts the paragraph break as one character and does not fold' do
        expect(legal_basis).not_to be_folded
      end
    end

    context 'without any possible cut' do
      let(:raw) { 'a' * 1000 }

      it 'does not fold' do
        expect(legal_basis).not_to be_folded
      end
    end
  end

  describe 'where to cut' do
    context 'with a line break between the 200th and the 600th character' do
      let(:raw) { "#{'z' * 100}\n#{'a' * 200}; #{'c' * 100}\n#{'d' * 600}" }

      it 'cuts at the last line break of the interval, before any semicolon or colon' do
        expect(legal_basis.head).to eq("#{'z' * 100}\n#{'a' * 200}; #{'c' * 100}")
        expect(legal_basis.tail).to eq('d' * 600)
      end
    end

    context 'without line break in the interval but with a semicolon and a colon' do
      let(:raw) { "#{'a' * 300}; #{'b' * 100}: #{'c' * 700}" }

      it 'cuts after the last semicolon or colon of the interval' do
        expect(legal_basis.head).to eq("#{'a' * 300}; #{'b' * 100}:")
        expect(legal_basis.tail).to eq('c' * 700)
        expect(legal_basis).to be_head_ends_with_punctuation
      end
    end

    context 'with a line break as the 200th character' do
      let(:raw) { "#{'a' * 199}\n#{'mot ' * 175}" }

      it 'cuts at it' do
        expect(legal_basis.head).to eq('a' * 199)
      end
    end

    context 'with a line break as the 601st character' do
      let(:raw) { "#{'mot ' * 149}mota\n#{'b' * 500}" }

      it 'ignores it and cuts at the last space before the 400th character' do
        expect(legal_basis.head).to eq(('mot ' * 100).strip)
      end
    end

    context 'with a line break before the 200th character only' do
      let(:raw) { "#{'a' * 150}\n#{'mot ' * 250}" }

      it 'ignores it and cuts at the last space before the 400th character' do
        expect(legal_basis.head).to eq("#{'a' * 150}\n#{('mot ' * 62).strip}")
      end
    end

    context 'with a line break after the 600th character only' do
      let(:raw) { "#{'mot ' * 162}\n#{'b' * 500}" }

      it 'ignores it and cuts at the last space before the 400th character' do
        expect(legal_basis.head).to eq(('mot ' * 100).strip)
      end
    end

    context 'with a semicolon before the 200th character only' do
      let(:raw) { "#{'a' * 150}; #{'mot ' * 250}" }

      it 'ignores it and cuts at the last space before the 400th character' do
        expect(legal_basis.head).to eq("#{'a' * 150}; #{('mot ' * 62).strip}")
        expect(legal_basis).not_to be_head_ends_with_punctuation
      end
    end

    context 'with an abbreviation ending with a period in the interval' do
      let(:raw) { "#{'mot ' * 60}article L. 123-5 #{'mot ' * 200}" }

      it 'does not cut after the period' do
        expect(legal_basis.head).to eq("#{'mot ' * 60}article L. 123-5 #{('mot ' * 35).strip}")
      end
    end

    context 'with an abbreviation just before the 400th character' do
      let(:raw) { "#{'mot ' * 97}art. L. 114-8 #{'mot ' * 200}" }

      it 'does not cut at a space following a period' do
        expect(legal_basis.head).to eq(('mot ' * 97).strip)
        expect(legal_basis.tail).to start_with('art. L. 114-8')
      end
    end

    context 'without line break, semicolon nor colon in the interval' do
      let(:raw) { ('abcd ' * 200).strip }

      it 'cuts at the last space before the 400th character' do
        expect(legal_basis.head).to eq(('abcd ' * 80).strip)
        expect(legal_basis.head.length).to eq(399)
        expect(legal_basis).to be_folded
        expect(legal_basis).not_to be_head_ends_with_punctuation
      end
    end
  end
end
