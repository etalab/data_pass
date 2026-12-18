class Admin::UpdateSetting < ApplicationOrganizer
  before do
    context.admin_event_name = 'setting_updated'
    context.setting_change_kind = :replacement
  end

  around do |organizer|
    ActiveRecord::Base.transaction { organizer.call }
  end

  organize Admin::CheckSettingEditable,
    Admin::ValidateSettingChange,
    Admin::CaptureSettingAttributes,
    Admin::PersistSettingValue,
    Admin::TrackEvent
end
