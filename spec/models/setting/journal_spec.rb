RSpec.describe Setting::Journal do
  let(:admin) { create(:user, :admin) }

  def change(key, value:, reason:)
    Admin::UpdateSetting.call(admin:, setting_change: Setting::Change.new(entry: Setting::Entry.new(key), value:, reason:))
  end

  before do
    Setting.invalidate_cache!
    change(:insee_calls_per_minute, value: '100', reason: 'Premier changement')
    change(:insee_calls_per_minute, value: '50', reason: 'Second changement')
    change(:piste_api_name, value: 'CaptchEtat v3', reason: 'Bascule PISTE')
    create(:admin_event, entity: Setting.find_by(key: 'piste_api_name'), name: 'user_banned')
  end

  describe '.last_change_by_key' do
    it 'keeps the most recent change of each setting' do
      last_changes = described_class.last_change_by_key

      expect(last_changes.transform_values(&:reason)).to eq(
        insee_calls_per_minute: 'Second changement',
        piste_api_name: 'Bascule PISTE',
      )
    end

    it 'leaves out the changes of a setting whose row was deleted' do
      Setting.find_by(key: 'piste_api_name').delete

      expect(described_class.last_change_by_key.keys).to eq(%i[insee_calls_per_minute])
    end
  end

  describe '.of' do
    it 'lists the changes of one setting, the most recent first' do
      expect(described_class.of(:insee_calls_per_minute).map(&:reason)).to eq(['Second changement', 'Premier changement'])
    end

    it 'leaves out the events that are not a change of setting' do
      expect(described_class.of(:piste_api_name).map(&:name)).to eq(%w[setting_updated])
    end
  end
end
