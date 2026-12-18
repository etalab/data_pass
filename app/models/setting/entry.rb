class Setting::Entry
  attr_reader :key

  def self.policy_class
    SettingPolicy
  end

  def initialize(key)
    @key = key.to_sym
    @definition = Setting.definition_for(key)
  end

  def type
    @definition[:type]
  end

  def format
    @definition[:format]
  end

  def secret?
    @definition[:secret] == true
  end

  def editable?
    !@definition[:console_only]
  end

  def source
    Setting.source_of(key)
  end

  def overridden?
    source == :database
  end

  def value
    Setting.fetch(key)
  rescue ArgumentError, TypeError
    nil
  end

  def readable?
    Setting.fetch(key)

    true
  rescue ArgumentError, TypeError
    false
  end

  def displayed_value
    secret? ? Setting::SecretMask.new(serialized_value).to_s : serialized_value
  end

  def serialized_value
    case value
    when nil then nil
    when Array then value.join(',')
    when ActiveSupport::Duration then value.to_i.to_s
    else value.to_s
    end
  end

  def prefilled_value
    return if secret?

    type == :list ? value.join("\n") : serialized_value
  end

  def to_param
    key.to_s
  end
end
