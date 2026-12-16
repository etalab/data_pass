RSpec.describe RemoveWalletIntendedUseRulebook do
  subject(:result) { described_class.call(authorization_request:, authorization_request_params: ActionController::Parameters.new, intended_use_id: use.id.to_s, rulebook_id:) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:rulebook_id) { WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl').id.to_s }

  it 'removes the attestation and its checked data, and focuses the button to add one' do
    expect(result).to be_success
    expect(use.reload.active_requested_rulebooks).to be_empty
    expect(WalletRegistry::IntendedUseClaim.count).to eq(0)
    expect(result.focus).to eq('add_rulebook')
  end

  context 'with a rulebook the use does not have' do
    let(:rulebook_id) { WalletRegistry::Rulebook.available.find_by!(identifier: 'pid').id.to_s }

    it 'finds nothing to remove' do
      expect { result }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
