RSpec.describe WalletRegistry::SummaryAlerts do
  subject(:alerts) { described_class.new(authorization_request, refusal:) }

  let(:authorization_request) { build(:authorization_request, :registre_wallet) }
  let(:refusal) { nil }

  describe '#incomplete_steps' do
    it 'groups the errors by step, in the order of the form' do
      authorization_request.errors.add(:contact_technique_email, :blank)
      authorization_request.errors.add(:wallet_service_name, :blank)
      authorization_request.errors.add(:identity_state, :wallet_organization_closed)

      expect(alerts.incomplete_steps).to eq(%w[wallet_organization wallet_service wallet_contacts])
    end

    it 'leaves aside the errors that no step can correct' do
      authorization_request.errors.add(:base, :wallet_official_identity_awaited)

      expect(alerts.incomplete_steps).to be_empty
    end
  end

  describe '#organization_refusal_messages' do
    it 'gives the reasons why the organization cannot be registered' do
      authorization_request.errors.add(:identity_state, :wallet_organization_closed)

      expect(alerts.organization_refusal_messages).to eq(authorization_request.errors.messages_for(:identity_state))
    end
  end

  describe '#focus' do
    it 'goes first to the official identity still awaited' do
      authorization_request.errors.add(:base, :wallet_official_identity_awaited)
      authorization_request.errors.add(:wallet_service_name, :blank)

      expect(alerts.focus).to eq(:identity_awaited)
    end

    it 'then goes to the steps to correct' do
      authorization_request.errors.add(:wallet_service_name, :blank)
      authorization_request.errors.add(:base, :all_terms_not_accepted)

      expect(alerts.focus).to eq(:incomplete_steps)
    end

    it 'then goes to the unchecked consents' do
      authorization_request.errors.add(:base, :all_terms_not_accepted)

      expect(alerts.focus).to eq(:consents)
    end

    context 'with a refusal of the executive submission' do
      let(:refusal) { :executive_not_certified }

      it { expect(alerts.focus?(:refusal)).to be true }
    end

    it { expect(alerts.focus).to be_nil }
  end

  describe '#first_unchecked_consent' do
    before { authorization_request.errors.add(:base, :all_terms_not_accepted) }

    it 'points to the first consent left unchecked' do
      authorization_request.wallet_registration_policy_accepted = '1'

      expect(alerts.first_unchecked_consent).to eq(:wallet_information_certified)
    end

    it 'points to nothing when another alert takes the focus' do
      authorization_request.errors.add(:wallet_service_name, :blank)

      expect(alerts.first_unchecked_consent).to be_nil
    end
  end
end
