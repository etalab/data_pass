module SettingsHelper
  SWITCH_TYPES = %i[enabled_if_true enabled_unless_false].freeze

  def setting_label(entry)
    t("admin.settings.keys.#{entry.key}.label")
  end

  def setting_description(entry)
    t("admin.settings.keys.#{entry.key}.description")
  end

  def setting_value_text(entry)
    return t('admin.settings.values.unreadable') unless entry.readable?
    return recorded_setting_value_text(entry.displayed_value) if entry.secret? || entry.displayed_value.blank?

    typed_setting_value_text(entry)
  end

  def typed_setting_value_text(entry)
    case entry.type
    when *SWITCH_TYPES then t("admin.settings.values.switch.#{entry.value}")
    when :duration then t('admin.settings.values.duration', count: entry.value.to_i, words: distance_of_time_in_words(entry.value))
    when :list then entry.value.to_sentence
    else entry.displayed_value
    end
  end

  def recorded_setting_value_text(displayed_value)
    return t('admin.settings.values.none') if displayed_value.blank?
    return t('admin.settings.values.masked') if displayed_value == Setting::SecretMask::ELLIPSIS

    displayed_value
  end

  def setting_switch?(entry)
    SWITCH_TYPES.include?(entry.type)
  end
end
