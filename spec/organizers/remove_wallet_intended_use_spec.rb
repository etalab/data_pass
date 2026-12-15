RSpec.describe RemoveWalletIntendedUse do
  subject(:result) { described_class.call(authorization_request:, authorization_request_params: ActionController::Parameters.new, intended_use_id:) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:intended_use_id) { use.id.to_s }

  it 'removes the use with its attestations and their data, and focuses the button to add one' do
    expect(result).to be_success
    expect(WalletRegistry::IntendedUse.where(authorization_request_id: authorization_request.id)).to be_empty
    expect(WalletRegistry::IntendedUseClaim.count).to eq(0)
    expect(result.focus).to eq('add_use')
  end

  context 'with a use of another request' do
    let(:intended_use_id) { create(:authorization_request, :registre_wallet, fill_all_attributes: true).wallet_intended_uses.first.id.to_s }

    it 'finds nothing to remove' do
      expect { result }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
