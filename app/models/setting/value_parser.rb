class Setting::ValueParser
  class InvalidValue < StandardError
    attr_reader :reason

    def initialize(reason)
      @reason = reason
      super("Invalid setting value: #{reason}")
    end
  end

  WHOLE_NUMBER = /\A\d+\z/
  SWITCH_POSITIONS = %w[true false].freeze

  def initialize(type, format: nil)
    @type = type
    @format = format
  end

  def parse(input)
    value = input.to_s.strip
    raise InvalidValue, :blank if value.empty?

    serialized = serialize(value)
    raise InvalidValue, :not_an_email if @format == :email && !emails?(serialized)

    serialized
  end

  private

  def serialize(value)
    case @type
    when :integer, :duration then whole_number(value)
    when :enabled_unless_false, :enabled_if_true then switch_position(value)
    when :list then list(value)
    else value
    end
  end

  def emails?(serialized)
    serialized.split(',').all? { |address| address.match?(URI::MailTo::EMAIL_REGEXP) }
  end

  def whole_number(value)
    raise InvalidValue, :not_a_whole_number unless value.match?(WHOLE_NUMBER) && value.to_i.positive?

    value.to_i.to_s
  end

  def switch_position(value)
    raise InvalidValue, :not_a_switch_position unless SWITCH_POSITIONS.include?(value)

    value
  end

  def list(value)
    items = value.split(Setting::LIST_SEPARATOR).map { |item| item.gsub(/\s/, '') }.compact_blank
    raise InvalidValue, :blank if items.empty?

    items.join(',')
  end
end
