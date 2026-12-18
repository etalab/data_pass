class Admin::CheckSettingOverridden < ApplicationInteractor
  def call
    return if context.setting_change.entry.overridden?

    context.fail!(error: :not_overridden)
  end
end
