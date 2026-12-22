RSpec.describe AuthorizationRequestEvent do
  it 'has valid factories' do
    AuthorizationRequestEvent::NAMES.each do |name|
      event = build(:authorization_request_event, name)

      expect(event).to be_valid
      expect(event.name).to eq(name)
    end
  end

  describe '#authorization_request' do
    it 'works for each event (except bulk_update)' do
      AuthorizationRequestEvent::NAMES.each do |name|
        next if name == 'bulk_update'

        expect(build(:authorization_request_event, name).authorization_request).to be_a(AuthorizationRequest), "for event #{name}"
      end
    end
  end

  describe 'retention' do
    subject(:event) { create(:authorization_request_event, :update, authorization_request:) }

    context 'when the request belongs to the wallet registry' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet) }

      it 'follows the wallet registry policy, without end date yet' do
        expect(event).to have_attributes(retention_policy: 'registre_wallet', keep_until: nil)
      end
    end

    context 'when the request is an authorization request' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise) }

      it 'follows the default policy' do
        expect(event.retention_policy).to eq('datapass')
      end
    end

    context 'when the event has no request' do
      subject(:event) { create(:authorization_request_event, :bulk_update) }

      let(:authorization_request) { nil }

      it 'follows the default policy' do
        expect(event.retention_policy).to eq('datapass')
      end
    end
  end
end
