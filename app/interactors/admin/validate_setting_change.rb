class Admin::ValidateSettingChange < ApplicationInteractor
  def call
    return if context.setting_change.valid?(context.setting_change_kind)

    context.fail!(error: :model_error, model: context.setting_change)
  end
end
