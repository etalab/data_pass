class Admin::CaptureSettingAttributes < ApplicationInteractor
  def call
    context.admin_entity_key = :setting
    context.admin_reason = context.setting_change.reason
    context.admin_before_attributes = {
      displayed_value: entry.displayed_value,
      source: entry.source,
    }
  end

  private

  def entry
    context.setting_change.entry
  end
end
