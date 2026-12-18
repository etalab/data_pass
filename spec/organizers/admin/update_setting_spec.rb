RSpec.describe Admin::UpdateSetting do
  subject(:update_setting) { described_class.call(admin:, setting_change:) }

  let(:admin) { create(:user, :admin) }
  let(:setting_change) { Setting::Change.new(entry: Setting::Entry.new(key), value:, reason:) }
  let(:key) { :insee_calls_per_minute }
  let(:value) { '100' }
  let(:reason) { 'L’INSEE a baissé notre quota' }

  before { Setting.invalidate_cache! }

  it { is_expected.to be_success }

  it 'changes what the application reads' do
    expect { update_setting }.to change { Setting.fetch(:insee_calls_per_minute) }.from(250).to(100)
  end

  it 'records who changed what, and why' do
    expect { update_setting }.to change(AdminEvent, :count).by(1)

    expect(AdminEvent.last).to have_attributes(
      name: 'setting_updated',
      admin:,
      entity: Setting.find_by(key: 'insee_calls_per_minute'),
      reason: 'L’INSEE a baissé notre quota',
      before_attributes: { 'displayed_value' => '250', 'source' => 'default' },
      after_attributes: { 'displayed_value' => '100', 'source' => 'database' },
    )
  end

  context 'when the setting is a secret' do
    let(:key) { :insee_password }
    let(:value) { 'new-secret-of-the-insee-account' }
    let(:reason) { 'Rotation annuelle' }

    before { Setting.set(:insee_password, 'old-secret-of-the-insee-account') }

    it 'replaces the secret' do
      expect { update_setting }.to change { Setting.fetch(:insee_password) }.to('new-secret-of-the-insee-account')
    end

    it 'keeps both secrets out of the journal' do
      update_setting

      journal = AdminEvent.last.to_json

      expect(journal).not_to include('secret-of-the-insee-account')
      expect(AdminEvent.last.before_attributes['displayed_value']).to eq('old-…')
      expect(AdminEvent.last.after_attributes['displayed_value']).to eq('new-…')
    end
  end

  shared_examples 'a refused change' do
    it { is_expected.to be_failure }

    it 'writes nothing' do
      expect { update_setting }.not_to(change { [Setting.count, AdminEvent.count, Setting.fetch(key)] })
    end
  end

  context 'without a reason' do
    let(:reason) { ' ' }

    it_behaves_like 'a refused change'

    it 'says so on the change' do
      expect(update_setting.model.errors.attribute_names).to eq([:reason])
    end
  end

  context 'with a value its type cannot read' do
    let(:value) { 'beaucoup' }

    it_behaves_like 'a refused change'

    it 'says so on the change' do
      expect(update_setting.model.errors.details[:value]).to eq([{ error: :not_a_whole_number }])
    end
  end

  context 'when the setting is kept to the console' do
    let(:key) { :proconnect_id_token_signature_check }
    let(:value) { 'false' }

    it_behaves_like 'a refused change'

    it 'explains why' do
      expect(update_setting.error).to eq(:console_only)
    end
  end
end
