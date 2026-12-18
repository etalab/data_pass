require 'rails_helper'

RSpec.describe AdminEvent do
  it 'has valid factory' do
    expect(build(:admin_event)).to be_valid
  end

  describe 'the reason of the change' do
    it 'is required for a change of setting' do
      expect(build(:admin_event, name: 'setting_updated')).not_to be_valid
      expect(build(:admin_event, name: 'setting_reset', reason: ' ')).not_to be_valid
      expect(build(:admin_event, name: 'setting_updated', reason: 'Rotation du secret')).to be_valid
    end

    it 'is not required for the other events' do
      expect(build(:admin_event, name: 'user_banned')).to be_valid
    end
  end
end
