class Setting::Change
  include ActiveModel::Model

  attr_accessor :entry, :value, :reason

  validates :reason, presence: true
  validate :value_readable_by_its_type, on: :replacement

  delegate :key, to: :entry

  def serialized_value
    Setting::ValueParser.new(entry.type, format: entry.format).parse(value)
  end

  private

  def value_readable_by_its_type
    serialized_value
  rescue Setting::ValueParser::InvalidValue => e
    errors.add(:value, e.reason)
  end
end
