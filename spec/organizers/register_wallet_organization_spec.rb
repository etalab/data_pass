RSpec.describe RegisterWalletOrganization do
  describe '.call' do
    subject(:register) { described_class.call(authorization_request:, user: verifier) }

    let!(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted) }
    let(:verifier) { create(:user, :wallet_verifier) }

    def check_all(except: [])
      (WalletRegistry::IdentityCheck::POINTS - except).each do |point|
        create(:wallet_identity_check, authorization_request:, user: verifier, point:, result: 'conforming')
      end
    end

    context 'when every identity point is conforming' do
      before { check_all }

      it { is_expected.to be_success }

      it 'registers the organization' do
        expect { register }.to change { authorization_request.reload.state }.from('submitted').to('validated')
      end

      it 'freezes the data of the request in an authorization' do
        register

        expect(authorization_request.reload.latest_authorization).to have_attributes(
          applicant: authorization_request.applicant,
          data: hash_including('wallet_service_name' => 'Vélocité Libre-service')
        )
      end

      it_behaves_like 'creates an event', event_name: :approve, entity_type: :authorization

      it 'records the authorization as a wallet registration' do
        register

        expect(authorization_request.reload.latest_authorization).to be_a(WalletRegistration)
      end

      it 'traces the verifier who registered the organization' do
        register

        expect(AuthorizationRequestEvent.last).to have_attributes(user: verifier, authorization_request:)
      end
    end

    context 'when a point is still to verify' do
      before { check_all(except: %w[website]) }

      it { is_expected.to be_failure }

      it 'leaves the request in verification' do
        expect { register }.not_to change { authorization_request.reload.state }
      end

      it 'creates neither an authorization nor an event' do
        expect { register }.not_to change { [Authorization.count, AuthorizationRequestEvent.count] }
      end
    end

    context 'when the request refuses the transition to registered' do
      before do
        check_all
        allow(authorization_request).to receive(:approve).and_return(false)
      end

      it { is_expected.to be_failure }

      it 'leaves no authorization behind' do
        expect { register }.not_to change(Authorization, :count)
      end

      it 'tells that the registration failed, not that a point is missing' do
        expect(register.error[:key]).to eq(:trigger_event_failed)
      end
    end

    context 'when another verifier registered the organization in the meantime' do
      subject(:register) { described_class.call(authorization_request: stale_request, user: verifier) }

      let(:stale_request) { AuthorizationRequest.find(authorization_request.id) }

      before do
        check_all
        stale_request
        described_class.call(authorization_request: AuthorizationRequest.find(authorization_request.id), user: verifier)
      end

      it { is_expected.to be_failure }

      it 'registers the organization only once' do
        expect { register }.not_to change { [Authorization.count, AuthorizationRequestEvent.count] }
      end
    end
  end
end
