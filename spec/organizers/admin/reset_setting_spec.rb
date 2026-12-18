RSpec.describe Admin::ResetSetting do
  subject(:reset_setting) { described_class.call(admin:, setting_change:) }

  let(:admin) { create(:user, :admin) }
  let(:setting_change) { Setting::Change.new(entry: Setting::Entry.new(:insee_calls_per_minute), reason:) }
  let(:reason) { 'Fin de l’incident INSEE' }

  before do
    Setting.invalidate_cache!
    Setting.set(:insee_calls_per_minute, '10')
  end

  it { is_expected.to be_success }

  it 'gives the setting back to what it inherits' do
    expect { reset_setting }.to change { Setting.fetch(:insee_calls_per_minute) }.from(10).to(250)
  end

  it 'records who removed the override, and why' do
    expect { reset_setting }.to change(AdminEvent, :count).by(1)

    expect(AdminEvent.last).to have_attributes(
      name: 'setting_reset',
      admin:,
      entity: Setting.find_by(key: 'insee_calls_per_minute'),
      reason: 'Fin de l’incident INSEE',
      before_attributes: { 'displayed_value' => '10', 'source' => 'database' },
      after_attributes: { 'displayed_value' => '250', 'source' => 'default' },
    )
  end

  context 'without a reason' do
    let(:reason) { nil }

    it { is_expected.to be_failure }

    it 'keeps the override' do
      expect { reset_setting }.not_to(change { [AdminEvent.count, Setting.fetch(:insee_calls_per_minute)] })
    end
  end

  context 'when the database does not override the setting' do
    before { Setting.unset(:insee_calls_per_minute) }

    it { is_expected.to be_failure }

    it 'explains why' do
      expect(reset_setting.error).to eq(:not_overridden)
    end
  end
end
