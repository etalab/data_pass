RSpec.describe Molecules::WalletRegistry::DelayComponent, type: :component do
  subject(:page_fragment) { render_inline(described_class.new(deadline:)) }

  let(:deadline) { instance_double(WalletRegistry::VerificationDeadline, status:, remaining_days:) }

  {
    [:on_time, 5] => ['5 jours ouvrés restants', nil],
    [:on_time, 2] => ['2 jours ouvrés restants', nil],
    [:warning, 1] => ['1 jour ouvré restant', 'fr-badge--warning'],
    [:warning, 0] => ['Dernier jour', 'fr-badge--warning'],
    [:overdue, -1] => ['Dépassé de 1 jour ouvré', 'fr-badge--error'],
    [:overdue, -3] => ['Dépassé de 3 jours ouvrés', 'fr-badge--error'],
  }.each do |(status, remaining_days), (label, badge_class)|
    context "with #{remaining_days} remaining day(s)" do
      let(:status) { status }
      let(:remaining_days) { remaining_days }

      it "reads « #{label} »" do
        expect(page_fragment.text.strip).to eq(label)
      end

      it "uses #{badge_class || 'no badge'}" do
        expect(page_fragment.css('.fr-badge').pluck('class').join).to badge_class ? include(badge_class) : be_empty
      end
    end
  end
end
