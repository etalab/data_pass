RSpec.describe Setting::Group do
  describe '.all' do
    subject(:groups) { described_class.all }

    it 'puts every declared setting in exactly one group' do
      expect(groups.flat_map(&:entries).map(&:key)).to match_array(Setting::DEFINITIONS.keys)
    end

    it 'leaves no declared setting without a named group' do
      expect(groups.map(&:name)).not_to include(described_class::UNGROUPED)
    end

    context 'when a setting is declared without a group' do
      before { stub_const('Setting::Group::KEYS_BY_NAME', { proconnect: %i[proconnect_id_token_signature_check] }) }

      it 'still lists it, in a last group' do
        expect(groups.last.name).to eq(described_class::UNGROUPED)
        expect(groups.last.entries.map(&:key)).to include(:brevo_api_key)
      end
    end
  end
end
