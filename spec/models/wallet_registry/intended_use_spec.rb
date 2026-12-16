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

  describe '#revoke!' do
    it 'keeps the intended use and dates its revocation, even once its start date has passed' do
      intended_use.update_column(:start_date, 1.month.ago.to_date)

      travel_to(Time.zone.local(2027, 3, 1, 10)) { intended_use.revoke! }

      expect(described_class.find(intended_use.id).revoked_at).to eq(Time.zone.local(2027, 3, 1, 10))
    end

    it 'keeps the first revocation date' do
      travel_to(Time.zone.local(2027, 3, 1)) { intended_use.revoke! }
      travel_to(Time.zone.local(2027, 4, 1)) { intended_use.revoke! }

      expect(intended_use.reload.revoked_at).to eq(Time.zone.local(2027, 3, 1))
    end

    it 'leaves the intended use out of the ones still valid' do
      intended_use.revoke!

      expect(described_class.not_revoked.where(authorization_request:)).to be_empty
    end
  end

  describe '#validity_end_date' do
    it 'is the planned end date while the intended use is not revoked' do
      intended_use.end_date = Date.new(2027, 6, 30)

      expect(intended_use.validity_end_date).to eq(Date.new(2027, 6, 30))
    end

    it 'is the revocation date once revoked, even before the planned end date' do
      intended_use.update_column(:end_date, Date.new(2027, 6, 30))
      travel_to(Time.zone.local(2027, 3, 1)) { intended_use.revoke! }

      expect(intended_use.validity_end_date).to eq(Date.new(2027, 3, 1))
    end

    it 'is empty without end date nor revocation' do
      expect(intended_use.validity_end_date).to be_nil
    end
  end
end
