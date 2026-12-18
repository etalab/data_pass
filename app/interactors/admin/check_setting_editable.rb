class Admin::CheckSettingEditable < ApplicationInteractor
  def call
    return if context.setting_change.entry.editable?

    context.fail!(error: :console_only)
  end
end
