RSpec.describe RecordWalletIdentityCheck do
  describe '.call' do
    subject(:record_identity_check) { described_class.call(authorization_request:, user: verifier, identity_check_params:) }

    let!(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted) }
    let(:verifier) { create(:user, :wallet_verifier) }
    let(:fingerprint) { WalletRegistry::IdentityVerification.new(authorization_request.reload).point_for('website').fingerprint }

    context 'when the point is conforming' do
      let(:identity_check_params) { { point: 'website', result: 'conforming', fingerprint: } }

      it { is_expected.to be_success }

      it 'records the choice with its author' do
        record_identity_check

        expect(authorization_request.wallet_identity_checks.last).to have_attributes(point: 'website', result: 'conforming', user: verifier)
      end

      it 'does not change the state of the request' do
        expect { record_identity_check }.not_to change { authorization_request.reload.state }
      end

      it 'creates no request event, which the applicant and API clients read' do
        expect { record_identity_check }.not_to change(AuthorizationRequestEvent, :count)
      end
    end

    context 'when the verifier changes their mind' do
      let(:identity_check_params) { { point: 'website', result: 'non_conforming', reason: 'Le site imite celui de la mairie.', fingerprint: } }

      before { described_class.call(authorization_request:, user: verifier, identity_check_params: { point: 'website', result: 'conforming', fingerprint: }) }

      it 'keeps each choice' do
        expect { record_identity_check }.to change { authorization_request.wallet_identity_checks.count }.from(1).to(2)
      end
    end

    context 'when the point is non conforming without a reason' do
      let(:identity_check_params) { { point: 'website', result: 'non_conforming', reason: '', fingerprint: } }

      it { is_expected.to be_failure }

      it 'records nothing' do
        expect { record_identity_check }.not_to change(AuthorizationRequestEvent, :count)
        expect(WalletRegistry::IdentityCheck.where(authorization_request:)).to be_empty
      end

      it 'returns the choice and its error' do
        expect(record_identity_check.wallet_identity_check.errors.details[:reason]).to include(error: :blank)
      end
    end

    context 'when the request is already decided' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, :validated) }
      let(:identity_check_params) { { point: 'website', result: 'conforming', fingerprint: } }

      it { is_expected.to be_failure }
    end

    context 'when the request was decided after the page was loaded' do
      subject(:record_identity_check) { described_class.call(authorization_request: stale_request, user: verifier, identity_check_params:) }

      let(:stale_request) { AuthorizationRequest.find(authorization_request.id) }
      let(:identity_check_params) { { point: 'website', result: 'conforming', fingerprint: } }

      before do
        stale_request
        authorization_request.update_column(:state, 'validated')
      end

      it { is_expected.to be_failure }

      it 'records neither the check nor its event' do
        expect { record_identity_check }.not_to change { [WalletRegistry::IdentityCheck.count, AuthorizationRequestEvent.count] }
      end
    end
  end
end
