RSpec.describe Molecules::WalletRegistry::IdentityCheckHistoryComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(identity_check:)) }

  let(:author) { create(:user, :wallet_verifier, given_name: 'Camille', family_name: 'Martin') }

  context 'with a conforming point' do
    let(:identity_check) { create(:wallet_identity_check, user: author, point: 'website') }

    it 'says which point the verifier classified, and how' do
      expect(rendered.text.squish).to include('MARTIN Camille a classé le point « Site internet » conforme.')
    end

    it 'has no details to expand' do
      expect(rendered.css('details')).to be_empty
    end
  end

  context 'with a non conforming point' do
    let(:identity_check) { create(:wallet_identity_check, :non_conforming, user: author, point: 'service_name', reason: 'La pièce ne porte pas ce nom.') }

    it 'gives its reason behind a native disclosure, which keeps the keyboard focus when opened' do
      expect(rendered.text.squish).to include('MARTIN Camille a classé le point « Nom du service » non conforme.')
      expect(rendered.css('details blockquote').text).to include('La pièce ne porte pas ce nom.')
      expect(rendered.css('details summary').text.squish).to eq('détails du contrôle du point « Nom du service »')
      expect(rendered.css('button')).to be_empty
    end
  end
end
