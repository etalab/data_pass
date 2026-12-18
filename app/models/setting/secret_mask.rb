class Setting::SecretMask
  LONGEST_VISIBLE_PREFIX = 4
  VISIBLE_SHARE_OF_THE_VALUE = 3
  ELLIPSIS = '…'.freeze

  def initialize(value)
    @value = value.to_s
  end

  def to_s
    return if @value.empty?

    "#{visible_prefix}#{ELLIPSIS}"
  end

  private

  def visible_prefix
    @value.first([@value.length / VISIBLE_SHARE_OF_THE_VALUE, LONGEST_VISIBLE_PREFIX].min)
  end
end
