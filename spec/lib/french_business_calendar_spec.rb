RSpec.describe FrenchBusinessCalendar do
  describe '.business_day?' do
    it 'is true on an ordinary weekday' do
      expect(described_class.business_day?(Date.new(2026, 11, 30))).to be(true)
    end

    it 'is false on weekends' do
      expect(described_class.business_day?(Date.new(2026, 11, 28))).to be(false)
      expect(described_class.business_day?(Date.new(2026, 11, 29))).to be(false)
    end

    it 'is false on each of the eleven national holidays' do
      holidays_2026 = %w[
        2026-01-01 2026-04-06 2026-05-01 2026-05-08 2026-05-14 2026-05-25
        2026-07-14 2026-08-15 2026-11-01 2026-11-11 2026-12-25
      ]

      expect(holidays_2026.map { |day| described_class.business_day?(Date.parse(day)) }).to all(be(false))
    end

    it 'follows Easter from one year to the next' do
      expect(%w[2027-03-29 2027-05-06 2027-05-17 2038-04-26].map { |day| described_class.business_day?(Date.parse(day)) }).to all(be(false))
    end
  end

  describe '.business_days_between' do
    it 'counts the business days after the first date up to the second one included' do
      expect(described_class.business_days_between(Date.new(2026, 10, 14), Date.new(2026, 10, 20))).to eq(4)
    end

    it 'is zero on the same day' do
      expect(described_class.business_days_between(Date.new(2026, 10, 14), Date.new(2026, 10, 14))).to eq(0)
    end
  end

  describe '.advance' do
    it 'returns the date reached after a number of business days' do
      expect(described_class.advance(Date.new(2026, 12, 21), 5)).to eq(Date.new(2026, 12, 29))
    end
  end
end
