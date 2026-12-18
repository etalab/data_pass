class Admin::ClearSettingValue < ApplicationInteractor
  def call
    context.setting = Setting.find_by!(key: context.setting_change.key.to_s)
    context.setting.update!(value: nil)
  end
end
