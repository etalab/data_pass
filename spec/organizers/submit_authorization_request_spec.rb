RSpec.describe SubmitAuthorizationRequest do
  describe '.call' do
    subject(:submit_authorization_request) { described_class.call(user: authorization_request.applicant, authorization_request:, authorization_request_params:) }

    let(:authorization_request_params) { nil }

    context 'with authorization request in draft state' do
      context 'with valid authorization request' do
        let(:authorization_request) { create(:authorization_request, authorization_request_kind, :draft, fill_all_attributes: true) }
        let(:authorization_request_kind) { :api_entreprise }
        let!(:valid_instructor) { create(:user, :instructor, authorization_request_types: %w[api_entreprise]) }

        it { is_expected.to be_success }

        it 'changes state to submitted' do
          expect { submit_authorization_request }.to change { authorization_request.reload.state }.from('draft').to('submitted')
        end

        it 'changes last_submitted_at to now' do
          expect { submit_authorization_request }.to change { authorization_request.reload.last_submitted_at }.to(be_within(1.second).of(Time.current))
        end

        it_behaves_like 'creates an event', event_name: :submit
        it_behaves_like 'delivers a webhook', event_name: :submit

        it 'creates a changelog' do
          expect { submit_authorization_request }.to change { authorization_request.changelogs.count }.by(1)
        end

        it 'notifies the instructors' do
          expect { submit_authorization_request }.to have_enqueued_mail(Instruction::AuthorizationRequestMailer, :submit)
        end
      end

      context 'with a request whose identity is read from the organization' do
        let(:authorization_request) { create(:authorization_request, :registre_wallet, :draft, fill_all_attributes: true) }

        it 'keeps a copy of the identity once submitted, whatever the INSEE data become' do
          submit_authorization_request
          authorization_request.organization.update!(insee_payload: nil)

          expect([authorization_request.reload.state, authorization_request.identity_legal_name]).to eq(['submitted', 'COMMUNE DE CLAMART'])
        end

        it 'copies the formats and paths of the requested attestations' do
          submit_authorization_request

          requested_rulebook = authorization_request.reload.wallet_intended_uses.first.requested_rulebooks.first
          expect([requested_rulebook.formats_copied_at, requested_rulebook.requested_claims.first.mdoc_path]).to all(be_present)
        end

        it 'stores the identifier of the organization in the registry' do
          submit_authorization_request

          expect(authorization_request.reload.wallet_organization_identifier).to eq("FR-SIREN.sandbox.#{authorization_request.organization.siret.first(9)}")
        end
      end

      context 'with invalid params' do
        let(:authorization_request) { create(:authorization_request, :api_entreprise, :draft, fill_all_attributes: true) }

        let(:authorization_request_params) { ActionController::Parameters.new(intitule: '') }

        it { is_expected.to be_failure }

        it 'does not change state' do
          expect { submit_authorization_request }.not_to change { authorization_request.reload.state }
        end

        it 'does not create an event' do
          expect { submit_authorization_request }.not_to change { authorization_request.events.count }
        end

        it 'does not updates params' do
          expect { submit_authorization_request }.not_to change { authorization_request.reload.intitule }
        end
      end

      context 'with missing checkbox' do
        let(:authorization_request) { create(:authorization_request, :api_entreprise, :draft, fill_all_attributes: true) }

        before do
          authorization_request.update!(terms_of_service_accepted: false)
        end

        it { is_expected.to be_failure }

        it 'does not change state' do
          expect { submit_authorization_request }.not_to change { authorization_request.reload.state }
        end

        it 'does not create an event' do
          expect { submit_authorization_request }.not_to change { authorization_request.events.count }
        end

        it 'does not updates params' do
          expect { submit_authorization_request }.not_to change { authorization_request.reload.intitule }
        end
      end

      context 'with invalid authorization request' do
        let(:authorization_request) { create(:authorization_request, :api_entreprise, :draft) }

        it { is_expected.to be_failure }

        it 'does not change state' do
          expect { submit_authorization_request }.not_to change { authorization_request.reload.state }
        end

        it 'does not create an event' do
          expect { submit_authorization_request }.not_to change { authorization_request.events.count }
        end
      end
    end

    context 'with authorization request in validated state' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated) }

      it { is_expected.to be_a_failure }

      it 'does not create an event' do
        expect { submit_authorization_request }.not_to change { authorization_request.events.count }
      end
    end
  end
end
