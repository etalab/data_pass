RSpec.describe ApplyWalletIntendedUseCommand do
  subject(:result) { described_class.call(authorization_request:, command:) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.active_wallet_intended_uses.sole }
  let(:pid) { WalletRegistry::Rulebook.available.find_by!(identifier: 'pid') }

  context 'with « add_attestation » of a retired rulebook' do
    let(:command) { "add_attestation:#{use.id}:#{pid.id}" }

    before { pid.update!(retired_at: Time.current) }

    it { is_expected.to be_failure }
  end

  context 'with a command on a use of another request' do
    let(:other_use) { create(:authorization_request, :registre_wallet, fill_all_attributes: true).wallet_intended_uses.sole }
    let(:command) { "remove_use:#{other_use.id}" }

    it { is_expected.to be_failure }
  end
end
