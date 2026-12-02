class WalletRegistry::VerificationDeadline
  BUSINESS_DAYS = 5
  WARNING_FROM_ELAPSED_DAYS = 4

  def initialize(submitted_at:, today: Date.current)
    @submitted_on = submitted_at.in_time_zone.to_date
    @today = today
  end

  def status
    return :overdue if remaining_days.negative?

    elapsed_days >= WARNING_FROM_ELAPSED_DAYS ? :warning : :on_time
  end

  def remaining_days
    BUSINESS_DAYS - elapsed_days
  end

  def due_date
    FrenchBusinessCalendar.advance(submitted_on, BUSINESS_DAYS)
  end

  private

  attr_reader :submitted_on, :today

  def elapsed_days
    @elapsed_days ||= FrenchBusinessCalendar.business_days_between(submitted_on, today)
  end
end
