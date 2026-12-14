RSpec.describe WalletRegistry::VerificationDeadline do
  subject(:deadline) { described_class.new(submitted_at:, today: Date.new(2026, 10, 20)) }

  {
    '2026-10-20' => [:on_time, 5],
    '2026-10-15' => [:on_time, 2],
    '2026-10-14' => [:warning, 1],
    '2026-10-13' => [:warning, 0],
    '2026-10-12' => [:overdue, -1],
    '2026-10-09' => [:overdue, -2],
  }.each do |submission_day, (status, remaining_days)|
    context "when submitted on #{submission_day}" do
      let(:submitted_at) { Time.zone.parse("#{submission_day} 10:00") }

      it "is #{status} with #{remaining_days} business day(s) remaining" do
        expect([deadline.status, deadline.remaining_days]).to eq([status, remaining_days])
      end
    end
  end

  context 'when submitted just after midnight in Paris' do
    let(:submitted_at) { Time.utc(2026, 10, 13, 22, 30) }

    it 'counts from the Paris date' do
      expect(deadline.remaining_days).to eq(1)
    end
  end

  describe '#due_date' do
    let(:submitted_at) { Time.zone.parse('2026-10-14 10:00') }

    it 'is the fifth business day after the submission' do
      expect(deadline.due_date).to eq(Date.new(2026, 10, 21))
    end
  end
end
