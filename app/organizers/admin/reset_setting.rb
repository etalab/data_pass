class Admin::ResetSetting < ApplicationOrganizer
  before do
    context.admin_event_name = 'setting_reset'
    context.setting_change_kind = :removal
  end

  around do |organizer|
    ActiveRecord::Base.transaction { organizer.call }
  end

  organize Admin::CheckSettingEditable,
    Admin::CheckSettingOverridden,
    Admin::ValidateSettingChange,
    Admin::CaptureSettingAttributes,
    Admin::ClearSettingValue,
    Admin::TrackEvent
end
