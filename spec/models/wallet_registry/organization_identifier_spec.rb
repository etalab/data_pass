RSpec.describe WalletRegistry::OrganizationIdentifier do
  describe '.for' do
    it 'qualifies the SIREN as a test identifier outside production' do
      expect(described_class.for('219200235')).to eq('FR-SIREN.sandbox.219200235')
    end

    it 'gives the SIREN under the national scheme in production' do
      allow(Rails.env).to receive(:production?).and_return(true)

      expect(described_class.for('219200235')).to eq('FR-SIREN.219200235')
    end

    it 'gives nothing without SIREN' do
      expect(described_class.for('')).to be_nil
    end
  end
end
