RSpec.describe WalletRegistry::PendingRecertification do
  subject(:pending) { described_class.from_session(described_class.issue(authorization_request:, user:, now: issued_at).to_session) }

  let(:authorization_request) { build_stubbed(:authorization_request, :registre_wallet) }
  let(:user) { build_stubbed(:user) }
  let(:issued_at) { Time.zone.parse('2026-11-19 10:00:00.5') }

  describe '#valid_for?' do
    def valid_for?(request: authorization_request, person: user, nonce: pending.nonce, now: issued_at + 1.minute)
      pending.valid_for?(authorization_request: request, user: person, nonce:, now:)
    end

    it { expect(valid_for?).to be true }
    it { expect(valid_for?(nonce: 'another-nonce')).to be false }
    it { expect(valid_for?(nonce: nil)).to be false }
    it { expect(valid_for?(request: build_stubbed(:authorization_request, :registre_wallet))).to be false }
    it { expect(valid_for?(person: build_stubbed(:user))).to be false }
    it { expect(valid_for?(now: issued_at + 16.minutes)).to be false }
  end

  describe '#with_verification' do
    it 'is certified once ProConnect certified the executive' do
      expect(pending.with_verification(succeeded: true)).to be_certified
    end

    it 'keeps the request, the person, the nonce and the time of the click' do
      verified = pending.with_verification(succeeded: true)

      expect([verified.authorization_request_id, verified.user_id, verified.nonce, verified.created_at]).to eq([pending.authorization_request_id, pending.user_id, pending.nonce, pending.created_at])
    end

    it 'names each refusal of ProConnect' do
      outcomes = %w[acr_not_dirigeant identity_mismatch siret_outside_siren organization_without_siren].map { |reason| pending.with_verification(succeeded: false, failure_reason: reason).outcome }

      expect(outcomes).to eq(%w[not_executive wrong_account wrong_organization organization_without_siren])
    end

    it 'counts any other failure as an interruption' do
      expect(pending.with_verification(succeeded: false, failure_reason: 'token_exchange_failed').outcome).to eq('interrupted')
    end

    it 'survives the session' do
      verified = pending.with_verification(succeeded: false, failure_reason: 'identity_mismatch')

      expect(described_class.from_session(verified.to_session).outcome).to eq('wrong_account')
    end

    it 'is not certified before the way back from ProConnect' do
      expect(pending).not_to be_certified
    end
  end
end
