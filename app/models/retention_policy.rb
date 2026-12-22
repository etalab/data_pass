class RetentionPolicy
  DEFAULT = 'datapass'.freeze

  PERIODS_AFTER_END = {
    'registre_wallet' => 10.years,
  }.freeze

  NAMES = [DEFAULT, *PERIODS_AFTER_END.keys].freeze

  def self.keep_until(name, ended_at)
    period = PERIODS_AFTER_END[name]

    ended_at.to_date + period if period
  end
end
