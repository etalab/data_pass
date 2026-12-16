RSpec.describe WalletRegistry::OrganizationIdentifier do
  describe '.for' do
    let(:organization) { build(:organization, siret: '21920023500014') }

    it 'qualifies the SIREN as a test identifier outside production' do
      expect(described_class.for(organization)).to eq('FR-SIREN.sandbox.219200235')
    end

    it 'gives the SIREN under the national scheme in production' do
      allow(Rails.env).to receive(:production?).and_return(true)

      expect(described_class.for(organization)).to eq('FR-SIREN.219200235')
    end

    it 'gives nothing for an organization without SIRET' do
      expect(described_class.for(build(:organization, :foreign))).to be_nil
    end

    it 'gives nothing without organization' do
      expect(described_class.for(nil)).to be_nil
    end
  end
end
