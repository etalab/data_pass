RSpec.describe WalletRegistry::IntendedUseDecorator, type: :decorator do
  describe '#totals' do
    subject(:totals) { use.decorate.totals }

    let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
    let(:use) { authorization_request.wallet_intended_uses.first }

    it 'counts the attestations and the requested data' do
      expect(totals).to eq('1 attestation, 1 donnée demandée')
    end

    context 'without any attestation' do
      before { use.requested_rulebooks.each(&:mark_for_destruction) }

      it 'says that no attestation is chosen' do
        expect(totals).to eq('Aucune attestation choisie')
      end
    end
  end
end
