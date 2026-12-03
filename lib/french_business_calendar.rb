class FrenchBusinessCalendar
  FIXED_HOLIDAYS = [[1, 1], [5, 1], [5, 8], [7, 14], [8, 15], [11, 1], [11, 11], [12, 25]].freeze
  DAYS_FROM_EASTER_TO_MOVABLE_HOLIDAYS = [1, 39, 50].freeze

  class << self
    def business_day?(date)
      !date.on_weekend? && !holiday?(date)
    end

    def business_days_between(start_date, end_date)
      ((start_date + 1)..end_date).count { |date| business_day?(date) }
    end

    def advance(date, business_days)
      ((date + 1)..).lazy.select { |day| business_day?(day) }.first(business_days).last
    end

    private

    def holiday?(date)
      FIXED_HOLIDAYS.include?([date.month, date.day]) ||
        DAYS_FROM_EASTER_TO_MOVABLE_HOLIDAYS.include?((date - easter_sunday(date.year)).to_i)
    end

    def easter_sunday(year)
      paschal_moon = days_from_march_equinox_to_paschal_moon(year)
      to_sunday = days_from_paschal_moon_to_sunday(year, paschal_moon)
      late_moon_correction = ((year % 19) + (11 * paschal_moon) + (22 * to_sunday)) / 451

      Date.new(year, 3, 22) + paschal_moon + to_sunday - (7 * late_moon_correction)
    end

    def days_from_march_equinox_to_paschal_moon(year)
      century = year / 100
      lunar_correction = (century - ((century + 8) / 25) + 1) / 3

      ((19 * (year % 19)) + century - (century / 4) - lunar_correction + 15) % 30
    end

    def days_from_paschal_moon_to_sunday(year, paschal_moon)
      century, year_of_century = year.divmod(100)

      (32 + (2 * (century % 4)) + (2 * (year_of_century / 4)) - paschal_moon - (year_of_century % 4)) % 7
    end
  end
end
