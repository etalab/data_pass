class Admin::PersistSettingValue < ApplicationInteractor
  def call
    context.setting = Setting.find_or_create_by!(key: context.setting_change.key.to_s)
    context.setting.update!(value: context.setting_change.serialized_value)
  end
end
