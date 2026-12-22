RSpec.describe WalletRegistry::RequestHistory do
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted) }
  let(:verifier) { create(:user, :wallet_verifier) }

  it 'merges the events of the request and the identity checks, most recent first' do
    older_event = create(:authorization_request_event, :submit, authorization_request:, created_at: 3.hours.ago)
    check = create(:wallet_identity_check, authorization_request:, user: verifier, created_at: 2.hours.ago)
    newer_event = create(:authorization_request_event, :submit, authorization_request:, created_at: 1.hour.ago)

    entries = described_class.new(authorization_request).entries

    expect(entries & [older_event, check, newer_event]).to eq([newer_event, check, older_event])
  end

  it 'leaves out the checks of other requests' do
    other_check = create(:wallet_identity_check)

    expect(described_class.new(authorization_request).entries).not_to include(other_check)
  end
end
