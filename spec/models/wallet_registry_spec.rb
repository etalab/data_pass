RSpec.describe WalletRegistry do
  describe 'SUPERVISORY_AUTHORITY' do
    subject(:authority) { described_class::SUPERVISORY_AUTHORITY }

    it 'names the French data protection authority' do
      expect(authority.slice('name', 'country')).to eq('name' => 'Commission nationale de l’informatique et des libertés', 'country' => 'FR')
    end

    it 'gives at least one way to reach it, as the registration requires' do
      expect(authority.values_at('formURI', 'email', 'phone').compact.flatten).not_to be_empty
    end
  end
end
