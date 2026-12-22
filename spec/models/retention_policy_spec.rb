RSpec.describe RetentionPolicy do
  describe '.keep_until' do
    let(:ended_at) { Time.zone.local(2027, 3, 14, 18, 30) }

    it 'keeps a wallet registry record ten years after its end' do
      expect(described_class.keep_until('registre_wallet', ended_at)).to eq(Date.new(2037, 3, 14))
    end

    it 'sets no date for the default policy' do
      expect(described_class.keep_until('datapass', ended_at)).to be_nil
    end
  end
end
