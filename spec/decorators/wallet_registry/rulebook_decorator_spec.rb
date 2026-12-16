RSpec.describe WalletRegistry::RulebookDecorator, type: :decorator do
  describe '#technical_line' do
    subject(:technical_line) { rulebook.decorate.technical_line }

    let(:rulebook) { WalletRegistry::Rulebook.available.find_by!(identifier: 'pid') }

    it 'gives the category, the version and the formats of the rulebook' do
      expect(technical_line).to eq("Catégorie : PID · #{rulebook.version_label} · Formats : SD-JWT VC, mdoc")
    end

    context 'when the rulebook gives no category' do
      before { rulebook.category = nil }

      it 'says so' do
        expect(technical_line).to start_with('Catégorie : Non indiquée dans le rulebook · ')
      end
    end
  end
end
