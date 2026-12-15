RSpec.describe AddWalletIntendedUse do
  subject(:result) { described_class.call(authorization_request:, authorization_request_params:) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:authorization_request_params) do
    ActionController::Parameters.new(wallet_intended_uses_attributes: { '0' => { id: use.id.to_s, name: 'Majorité' } })
  end

  it 'saves what was typed, adds an empty use, and opens it on its name' do
    expect(result).to be_success
    expect(authorization_request.reload.wallet_intended_uses.map(&:name)).to eq(['Majorité', nil])
    expect(result.opened_use).to eq(authorization_request.wallet_intended_uses.last)
    expect(result.focus).to eq('name')
  end
end
