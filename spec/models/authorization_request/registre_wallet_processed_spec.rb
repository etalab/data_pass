require 'rails_helper'

RSpec.describe AuthorizationRequest::RegistreWallet, '.processed' do
  subject(:processed) { described_class.processed.to_a }

  def request_in(state, decisions: {})
    create(:authorization_request, :registre_wallet, state:).tap do |authorization_request|
      decisions.each do |name, date|
        create(:authorization_request_event, name, authorization_request:, created_at: Time.zone.parse(date))
      end
    end
  end

  it 'lists registered and rejected requests, the latest decision first' do
    registered = request_in('validated', decisions: { approve: '2026-12-28 10:00' })
    rejected = request_in('refused', decisions: { refuse: '2026-12-29 10:00' })

    expect(processed).to eq([rejected, registered])
  end

  it 'gives the date of the decision' do
    request_in('validated', decisions: { approve: '2026-12-28 10:00' })

    expect(processed.first.decided_at).to eq(Time.zone.parse('2026-12-28 10:00'))
  end

  it 'leaves out the requests which are not decided' do
    %w[draft submitted changes_requested revoked].each { |state| request_in(state) }

    expect(processed).to be_empty
  end

  it 'keeps a decided request without a journal entry, after the dated ones' do
    undated = request_in('validated')
    dated = request_in('refused', decisions: { refuse: '2026-12-29 10:00' })

    expect(processed).to eq([dated, undated])
  end
end
