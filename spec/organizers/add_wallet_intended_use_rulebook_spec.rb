RSpec.describe AddWalletIntendedUseRulebook do
  subject(:result) { described_class.call(authorization_request:, authorization_request_params: ActionController::Parameters.new, intended_use_id: use.id.to_s, rulebook_id: pid.id.to_s) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:mdl) { WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl') }
  let(:pid) { WalletRegistry::Rulebook.available.find_by!(identifier: 'pid') }

  it 'adds the rulebook to the use, opens the use and focuses the new attestation' do
    expect(result).to be_success
    expect(use.reload.active_requested_rulebooks.map(&:rulebook)).to eq([mdl, pid])
    expect(result.opened_use).to eq(use)
    expect(result.focus).to eq("rulebook_#{pid.id}")
  end

  it 'keeps a single attestation when the rulebook is already there' do
    described_class.call(authorization_request:, authorization_request_params: ActionController::Parameters.new, intended_use_id: use.id.to_s, rulebook_id: mdl.id.to_s)

    expect(use.reload.active_requested_rulebooks.map(&:rulebook)).to eq([mdl])
  end

  context 'with a retired rulebook' do
    before { pid.update!(retired_at: Time.current) }

    it 'finds nothing to add' do
      expect { result }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
