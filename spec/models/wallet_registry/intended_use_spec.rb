RSpec.describe WalletRegistry::IntendedUse do
  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:intended_use) { authorization_request.wallet_intended_uses.first }

  describe '#identifier' do
    it 'is a UUID given by the database at creation' do
      expect(intended_use.identifier).to match(/\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/)
    end

    it 'differs from one intended use to another' do
      other_request = create(:authorization_request, :registre_wallet, fill_all_attributes: true)

      expect(other_request.wallet_intended_uses.first.identifier).not_to eq(intended_use.identifier)
    end

    it 'stays the same when the intended use is updated' do
      original_identifier = intended_use.identifier

      intended_use.update!(name: 'Vérifier l’âge')

      expect(intended_use.reload.identifier).to eq(original_identifier)
    end

    it 'cannot be overwritten' do
      expect { intended_use.update(identifier: SecureRandom.uuid) }.to raise_error(ActiveRecord::ReadonlyAttributeError)
    end
  end
end
