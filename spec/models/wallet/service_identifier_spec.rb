RSpec.describe Wallet::ServiceIdentifier do
  describe '.from_name' do
    {
      'Vélo Été' => 'velo-ete',
      'Œuvre d’art  & Cie !' => 'oeuvre-d-art-cie',
      '  Libre-service Lyon ' => 'libre-service-lyon',
    }.each do |name, identifier|
      it "proposes « #{identifier} » for « #{name} »" do
        expect(described_class.from_name(name)).to eq(identifier)
      end
    end
  end

  describe '.proposal' do
    subject(:proposal) { described_class.proposal(name:, former_name:, identifier:) }

    let(:former_name) { 'Vélo Été' }

    context 'when the identifier is empty' do
      let(:name) { 'Vélo Été' }
      let(:identifier) { '' }

      it { is_expected.to eq('velo-ete') }
    end

    context 'when the applicant typed an identifier' do
      let(:name) { 'Vélo Été Lyon' }
      let(:identifier) { 'mon-service' }

      it { is_expected.to be_nil }
    end

    context 'when the name changes and the identifier was proposed from the former name' do
      let(:name) { 'Vélo Été Lyon' }
      let(:identifier) { 'velo-ete' }

      it { is_expected.to eq('velo-ete-lyon') }
    end

    context 'when the name is empty' do
      let(:name) { '' }
      let(:identifier) { '' }

      it { is_expected.to be_nil }
    end
  end
end
