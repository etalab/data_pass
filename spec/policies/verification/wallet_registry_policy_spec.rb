require 'rails_helper'

RSpec.describe Verification::WalletRegistryPolicy do
  subject(:policy) { described_class.new(UserContext.new(user, 'localhost'), %i[verification wallet_registry]) }

  context 'with the verifier role' do
    let(:user) { create(:user, :wallet_verifier) }

    it { expect(policy.show?).to be true }

    it { expect(policy.check_identity?).to be true }

    it { expect(policy.register?).to be false }
  end

  context 'with the verifier role when the decisions are open' do
    let(:user) { create(:user, :wallet_verifier) }

    before { Setting.set(:wallet_registry_verifier_decisions_open, 'true') }

    it { expect(policy.register?).to be true }
  end

  [[], %w[admin], %w[dinum:*:instructor], %w[dinum:*:manager], %w[dinum:registre_wallet:instructor]].each do |roles|
    context "with roles #{roles}" do
      let(:user) { create(:user, roles:) }

      it { expect(policy.show?).to be false }

      it { expect(policy.check_identity?).to be false }

      it { expect(policy.register?).to be false }
    end
  end
end
