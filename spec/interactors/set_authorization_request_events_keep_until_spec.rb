RSpec.describe SetAuthorizationRequestEventsKeepUntil, type: :interactor do
  subject(:set_keep_until) { described_class.call(authorization_request:, ended_at:) }

  let(:ended_at) { Time.zone.local(2027, 3, 14, 18, 30) }
  let(:ten_years_after_end) { Date.new(2037, 3, 14) }

  context 'with a wallet registry request' do
    let(:authorization_request) { create(:authorization_request, :registre_wallet) }
    let!(:event) { create(:authorization_request_event, :update, authorization_request:) }

    it 'keeps its journal ten years after the end' do
      set_keep_until

      expect(event.reload.keep_until).to eq(ten_years_after_end)
    end

    it 'never shortens a longer retention' do
      event.update!(keep_until: Date.new(2040, 1, 1))

      set_keep_until

      expect(event.reload.keep_until).to eq(Date.new(2040, 1, 1))
    end

    it 'extends a shorter retention' do
      event.update!(keep_until: Date.new(2030, 1, 1))

      set_keep_until

      expect(event.reload.keep_until).to eq(ten_years_after_end)
    end
  end

  context 'with a request under the default policy' do
    let(:authorization_request) { create(:authorization_request, :api_entreprise) }
    let!(:event) { create(:authorization_request_event, :update, authorization_request:) }

    it 'leaves the journal without date' do
      set_keep_until

      expect(event.reload.keep_until).to be_nil
    end
  end
end
