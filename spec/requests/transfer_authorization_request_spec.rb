RSpec.describe 'Transfer of an authorization request' do
  let(:applicant) { create(:user) }
  let(:organization) { applicant.current_organization }
  let(:colleague) { create(:user, skip_organization_creation: true) }
  let!(:authorization_request) { create(:authorization_request, kind, :validated, applicant:, organization:) }

  before { colleague.add_to_organization(organization, current: true) }

  def transfer_to(new_applicant)
    { authorization_request_transfer: { to: new_applicant.email } }
  end

  %i[api_particulier_demarche_numerique api_particulier formulaire_qf api_entreprise].each do |protected_kind|
    context "with #{protected_kind}, whose self-service transfer is disabled" do
      let(:kind) { protected_kind }

      it 'refuses a colleague who calls the transfer directly to take the request over' do
        sign_in(colleague)

        expect { post authorization_request_transfer_index_path(authorization_request) }
          .not_to change { authorization_request.reload.applicant }.from(applicant)
        expect(response).to redirect_to(dashboard_path)
        expect(authorization_request.transfers).to be_empty
      end

      it 'refuses the applicant who calls the transfer directly to give the request away' do
        sign_in(applicant)

        expect { post authorization_request_transfer_index_path(authorization_request), params: transfer_to(colleague) }
          .not_to change { authorization_request.reload.applicant }.from(applicant)
        expect(response).to redirect_to(dashboard_path)
        expect(authorization_request.transfers).to be_empty
      end

      it 'still lets an instructor transfer the request' do
        sign_in(create(:user, :instructor, authorization_request_types: [protected_kind]))

        expect { post instruction_authorization_request_transfer_index_path(authorization_request), params: transfer_to(colleague) }
          .to change { authorization_request.reload.applicant }.from(applicant).to(colleague)
      end
    end
  end

  context 'with a type whose self-service transfer stays enabled' do
    let(:kind) { :api_scolarite }

    it 'still lets a colleague take the request over' do
      sign_in(colleague)

      expect { post authorization_request_transfer_index_path(authorization_request) }
        .to change { authorization_request.reload.applicant }.from(applicant).to(colleague)
    end
  end
end
