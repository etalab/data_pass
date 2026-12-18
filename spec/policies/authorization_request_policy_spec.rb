RSpec.describe AuthorizationRequestPolicy do
  let(:instance) { described_class.new(user_context, authorization_request_class) }
  let(:user_context) { UserContext.new(user) }
  let(:user) { create(:user) }

  describe '#new?' do
    subject { instance.new? }

    describe 'HubEE' do
      let(:authorization_request_class) { AuthorizationRequest::HubEECertDC }

      context 'when there already is an authorization_request archived' do
        before { create(:authorization_request, :hubee_cert_dc, :archived, applicant: user) }

        it { is_expected.to be_truthy }
      end

      context 'when there already is another authorization_request not archived' do
        before { create(:authorization_request, :hubee_cert_dc, applicant: user) }

        it { is_expected.to be_truthy }
      end
    end
  end

  describe '#create?' do
    subject { instance.create? }

    describe 'HubEE CertDC' do
      let(:authorization_request_class) { AuthorizationRequest::HubEECertDC }

      context 'when there already is an authorization_request archived' do
        before { create(:authorization_request, :hubee_cert_dc, :archived, applicant: user) }

        it { is_expected.to be_truthy }
      end

      context 'when there already is another authorization_request not archived' do
        before { create(:authorization_request, :hubee_cert_dc, applicant: user) }

        it { is_expected.to be_falsey }
      end

      context 'when there already is another authorization_request refused' do
        before { create(:authorization_request, :hubee_cert_dc, :refused, applicant: user) }

        it { is_expected.to be_truthy }
      end

      context 'when there already is another authorization_request revoked' do
        before { create(:authorization_request, :hubee_cert_dc, :revoked, applicant: user) }

        it { is_expected.to be_truthy }
      end
    end

    describe 'HubEE DILA' do
      let(:authorization_request_class) { AuthorizationRequest::HubEEDila }

      context 'when there already is an authorization_request archived' do
        before { create(:authorization_request, :hubee_dila, :archived, applicant: user) }

        it { is_expected.to be_truthy }
      end

      context 'when there already is another authorization_request not archived' do
        before { create(:authorization_request, :hubee_dila, applicant: user) }

        it { is_expected.to be_falsey }
      end
    end
  end

  describe '#submit?' do
    subject { instance.submit? }

    let(:authorization_request_class) { authorization_request }

    context 'with a wallet registry draft of a company, whose executive must reconnect' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user) }

      before { authorization_request.organization.update!(insee_payload: authorization_request.organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'categorieJuridiqueUniteLegale' => '5710' } })) }

      it 'sends the executive through the reconnection instead' do
        expect([instance.submit?, instance.submit_as_executive?]).to eq([false, true])
      end
    end

    context 'with a wallet registry draft whose public sector is unknown' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user) }

      before { authorization_request.organization.update!(insee_payload: authorization_request.organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'categorieJuridiqueUniteLegale' => nil } })) }

      it 'offers the classic submission, refused by the validation until the sector is known' do
        expect([instance.submit?, instance.submit_as_executive?]).to eq([true, false])
      end
    end
  end

  describe '#submit_reopening?' do
    subject { instance.submit_reopening? }

    let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated, applicant: user) }
    let(:authorization_request_class) { authorization_request }

    context 'when the user is from another organization' do
      let(:another_user) { create(:user) }
      let(:user_context) { UserContext.new(another_user) }

      it { is_expected.to be false }
    end

    context 'when the user is from the same organization' do
      context 'when data has not changed' do
        it { is_expected.to be false }
      end

      context 'when data has changed' do
        before do
          authorization_request.data['intitule'] = 'Meilleur titre'
        end

        it { is_expected.to be true }
      end

      context 'when the latest approval predates an attribute added to the form since' do
        let(:authorization_request) { create(:authorization_request, :api_ficoba_sandbox, :validated, applicant: user) }
        let(:attributes_added_since) { %w[adresse_ip_publique contact_technique_adresse contact_technique_adresse_complement] }

        before do
          authorization = authorization_request.latest_authorization
          authorization.update!(data: authorization.data.except(*attributes_added_since))
          authorization_request.data = authorization_request.data.except(*attributes_added_since)
        end

        context 'when the applicant fills it in' do
          before { authorization_request.data['adresse_ip_publique'] = '198.51.100.24' }

          it { is_expected.to be true }
        end

        context 'when the applicant only saves it blank' do
          before { authorization_request.data['contact_technique_adresse_complement'] = '' }

          it { is_expected.to be false }
        end
      end

      context 'when only documents differ from the latest approval' do
        let(:authorization_request) { create(:authorization_request, :api_ficoba_sandbox, :validated, applicant: user) }
        let(:attach_maquette!) do
          authorization_request.maquette_projet.attach(io: Rails.root.join('spec/fixtures/dummy.pdf').open, filename: 'dummy.pdf')
        end

        context 'when a document has been added since' do
          before { attach_maquette! }

          it { is_expected.to be true }
        end

        context 'when a document approved has been removed since' do
          before do
            attach_maquette!
            snapshot = authorization_request.latest_authorization.documents.create!(identifier: 'maquette_projet')
            snapshot.files.attach(authorization_request.maquette_projet.attachments.last.blob)
            authorization_request.maquette_projet.attachments.last.destroy!
            authorization_request.reload
          end

          it { is_expected.to be true }
        end

        context 'when documents are the ones approved' do
          before do
            attach_maquette!
            snapshot = authorization_request.latest_authorization.documents.create!(identifier: 'maquette_projet')
            snapshot.files.attach(authorization_request.maquette_projet.attachments.last.blob)
          end

          it { is_expected.to be false }
        end
      end

      context 'when the request still holds data of the next stage' do
        let(:authorization_request) { create(:authorization_request, :api_ficoba_sandbox, :validated, applicant: user) }

        before { authorization_request.data['safety_certification_authority_name'] = 'Jean Dupont' }

        it { is_expected.to be false }
      end
    end
  end

  describe '#manual_transfer?' do
    subject { instance.manual_transfer_from_instructor? }

    context 'with a DGFIP draft production (non-regression test)' do
      let(:authorization_request) { create(:authorization_request, :api_impot_particulier_production, :draft, applicant: user) }
      let(:authorization_request_class) { authorization_request }

      it { is_expected.to be true }
    end

    context 'with a wallet registry request, whose transfer is disabled' do
      let(:authorization_request_class) { authorization_request }

      context 'when it is a draft' do
        let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user) }

        it 'offers neither the transfer nor the manual transfer page' do
          expect([instance.transfer?, instance.manual_transfer_from_instructor?]).to eq([false, false])
        end
      end

      context 'when it is submitted' do
        let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, applicant: user) }

        it 'offers neither the transfer nor the manual transfer page, since a registry request is never transferable' do
          expect([instance.transfer?, instance.manual_transfer_from_instructor?]).to eq([false, false])
        end
      end

      context 'when the organization is registered' do
        let(:authorization_request) { create(:authorization_request, :registre_wallet, :validated, applicant: user) }

        it 'offers neither the transfer nor the manual transfer page' do
          expect([instance.transfer?, instance.manual_transfer_from_instructor?]).to eq([false, false])
        end
      end
    end
  end

  describe '#refresh_identity?' do
    subject { instance.refresh_identity? }

    let(:authorization_request_class) { authorization_request }

    context 'with a wallet registry draft whose identity was retrieved' do
      let(:organization) { create(:organization, siret: '21920023500014') }
      let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user, organization:) }

      before { user.add_to_organization(organization, current: true) }

      it { is_expected.to be true }
    end

    context 'with a submitted wallet registry request' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, applicant: user) }

      it { is_expected.to be false }
    end

    context 'with a wallet registry draft whose identity could not be retrieved' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user) }

      before { authorization_request.organization.update!(insee_payload: nil, insee_consecutive_failures: 1) }

      it { is_expected.to be true }
    end

    context 'with a wallet registry draft whose identity is still loading' do
      let(:authorization_request) { create(:authorization_request, :registre_wallet, applicant: user) }

      before { authorization_request.organization.update!(insee_payload: nil) }

      it { is_expected.to be true }
    end

    context 'with a definition without identity sources' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, applicant: user) }

      it { is_expected.to be false }
    end
  end

  describe '#reopen?' do
    subject { instance.reopen? }

    let(:authorization_request_class) { authorization_request }

    context 'when there are no authorizations' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :draft, applicant: user) }

      it { is_expected.to be false }
    end

    context 'when there is at least one authorization' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated, applicant: user) }

      context 'when reopening feature is disabled' do
        before do
          allow(authorization_request.definition).to receive(:feature?).with(:reopening).and_return(false)
        end

        it { is_expected.to be false }
      end

      context 'when user is not the applicant or not from the same organization' do
        let(:another_user) { create(:user) }
        let(:user_context) { UserContext.new(another_user) }

        it { is_expected.to be false }
      end

      context 'when user is the request applicant, from the same organization but not authorization applicant' do
        let(:another_user) { create(:user) }
        let(:user_context) { UserContext.new(another_user) }

        before do
          another_user.add_to_organization(authorization_request.organization, verified: true, current: true)
          authorization_request.update!(applicant: another_user)
        end

        it { is_expected.to be true }
      end

      context 'when authorization is not reopenable' do
        context 'when authorization is not active' do
          before do
            authorization_request.latest_authorization.update!(state: 'revoked')
          end

          it { is_expected.to be false }
        end

        context 'when request is currently being reopened' do
          before do
            authorization_request.update!(reopened_at: 1.hour.ago, state: 'draft')
          end

          it { is_expected.to be false }
        end
      end

      context 'when all conditions are met' do
        it { is_expected.to be true }
      end

      context 'with multiple authorizations where one is reopenable' do
        before do
          create(:authorization, request: authorization_request, authorization_request_class: authorization_request.type, state: 'revoked', created_at: 1.day.ago)
        end

        it { is_expected.to be true }
      end
    end
  end

  describe '#events?' do
    subject { instance.events? }

    let(:authorization_request_class) { authorization_request }
    let(:authorization_request) { create(:authorization_request, :api_entreprise, :submitted, applicant: user) }

    context 'when user is the applicant' do
      it { is_expected.to be true }
    end

    context 'when user is a verified organization member' do
      let(:org_member) { create(:user) }
      let(:user_context) { UserContext.new(org_member) }

      before do
        org_member.add_to_organization(authorization_request.organization, verified: true, current: true)
      end

      it { is_expected.to be true }
    end

    context 'when user is a reporter for the authorization type' do
      let(:reporter) { create(:user, :reporter, authorization_request_types: %i[api_entreprise]) }
      let(:user_context) { UserContext.new(reporter) }

      it { is_expected.to be true }
    end

    context 'when user is a designated contact' do
      let(:contact_user) { create(:user) }
      let(:user_context) { UserContext.new(contact_user) }

      before do
        authorization_request.update!(data: authorization_request.data.merge('contact_metier_email' => contact_user.email))
      end

      it { is_expected.to be false }
    end

    context 'when user has no relation to the request' do
      let(:random_user) { create(:user) }
      let(:user_context) { UserContext.new(random_user) }

      it { is_expected.to be false }
    end
  end

  describe '#messages?' do
    subject { instance.messages? }

    let(:authorization_request_class) { authorization_request }
    let(:authorization_request) { create(:authorization_request, :api_entreprise, :submitted, applicant: user) }

    context 'when user is the applicant' do
      it { is_expected.to be true }
    end

    context 'when user is a verified organization member' do
      let(:org_member) { create(:user) }
      let(:user_context) { UserContext.new(org_member) }

      before do
        org_member.add_to_organization(authorization_request.organization, verified: true, current: true)
      end

      it { is_expected.to be true }
    end

    context 'when user is a reporter for the authorization type' do
      let(:reporter) { create(:user, :reporter, authorization_request_types: %i[api_entreprise]) }
      let(:user_context) { UserContext.new(reporter) }

      it { is_expected.to be true }
    end

    context 'when user is a designated contact' do
      let(:contact_user) { create(:user) }
      let(:user_context) { UserContext.new(contact_user) }

      before do
        authorization_request.update!(data: authorization_request.data.merge('contact_metier_email' => contact_user.email))
      end

      it { is_expected.to be false }
    end

    context 'when messaging feature is disabled' do
      before do
        allow(authorization_request.definition).to receive(:feature?).with(:messaging).and_return(false)
      end

      it { is_expected.to be false }
    end
  end

  describe '#send_message?' do
    subject { instance.send_message? }

    let(:authorization_request_class) { authorization_request }
    let(:authorization_request) { create(:authorization_request, :api_entreprise, :submitted, applicant: user) }

    context 'when user is the applicant' do
      it { is_expected.to be true }
    end

    context 'when user is a verified organization member but not the applicant' do
      let(:org_member) { create(:user) }
      let(:user_context) { UserContext.new(org_member) }

      before do
        org_member.add_to_organization(authorization_request.organization, verified: true, current: true)
      end

      it { is_expected.to be false }
    end

    context 'when user is a reporter for the authorization type' do
      let(:reporter) { create(:user, :reporter, authorization_request_types: %i[api_entreprise]) }
      let(:user_context) { UserContext.new(reporter) }

      it { is_expected.to be false }
    end
  end

  describe '#cancel_next_stage?' do
    subject { instance.cancel_next_stage? }

    let(:authorization_request_class) { authorization_request }

    context 'when production request comes from a validated sandbox' do
      let(:authorization_request) { create(:authorization_request, :api_sfip_production, :draft, applicant: user) }

      it { is_expected.to be true }
    end

    context 'when production request was created through an editor form' do
      let(:authorization_request) { create(:authorization_request, :api_sfip_editeur, :draft, applicant: user) }

      it { is_expected.to be false }
    end

    context 'when editor request is reopened with only a production authorization' do
      let(:authorization_request) { create(:authorization_request, :api_sfip_editeur, :reopened, applicant: user) }

      it { is_expected.to be false }
    end
  end

  describe '#authorizations?' do
    subject { instance.authorizations? }

    let(:authorization_request_class) { authorization_request }
    let(:authorization_request) { create(:authorization_request, :api_entreprise, :submitted, applicant: user) }

    context 'when user is the applicant' do
      it { is_expected.to be true }
    end

    context 'when user is a verified organization member' do
      let(:org_member) { create(:user) }
      let(:user_context) { UserContext.new(org_member) }

      before do
        org_member.add_to_organization(authorization_request.organization, verified: true, current: true)
      end

      it { is_expected.to be true }
    end

    context 'when user is a reporter for the authorization type' do
      let(:reporter) { create(:user, :reporter, authorization_request_types: %i[api_entreprise]) }
      let(:user_context) { UserContext.new(reporter) }

      it { is_expected.to be true }
    end

    context 'when user is a designated contact' do
      let(:contact_user) { create(:user) }
      let(:user_context) { UserContext.new(contact_user) }

      before do
        authorization_request.update!(data: authorization_request.data.merge('contact_metier_email' => contact_user.email))
      end

      it { is_expected.to be false }
    end
  end

  describe '#france_connected_authorizations?' do
    subject { instance.france_connected_authorizations? }

    let(:authorization_request_class) { authorization_request }

    context 'when not a france_connect request without FC link' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :submitted, applicant: user) }

      it { is_expected.to be false }
    end

    context 'when non-FC request with linked FC authorizations by france_connect_authorization_id' do
      let(:fc_authorization_request) { create(:authorization_request, :france_connect, :validated, applicant: user) }
      let(:authorization_request) do
        create(:authorization_request, :api_droits_cnam, :validated, applicant: user).tap do |ar|
          ar.update!(data: ar.data.merge('france_connect_authorization_id' => fc_authorization_request.latest_authorization.id.to_s))
        end
      end

      it { is_expected.to be false }
    end

    context 'when non-FC request with auto-generated FC child authorization' do
      let(:authorization_request) { create(:authorization_request, :api_particulier, :validated, applicant: user) }

      before do
        fc_auth = create(:authorization,
          request: authorization_request,
          authorization_request_class: 'AuthorizationRequest::FranceConnect',
          parent_authorization_id: authorization_request.latest_authorization.id)
        link_fc_authorization_to_request(authorization_request, fc_auth)
      end

      it { is_expected.to be true }
    end

    context 'when france_connect request without referencing authorizations' do
      let(:authorization_request) { create(:authorization_request, :france_connect, :validated, applicant: user) }

      it { is_expected.to be false }
    end

    context 'when france_connect request with referencing authorizations' do
      let(:authorization_request) { create(:authorization_request, :france_connect, :validated, applicant: user) }

      before do
        api_request = create(:authorization_request, :api_droits_cnam, :validated, applicant: user)
        link_fc_authorization_to_request(api_request, authorization_request.latest_authorization)
      end

      it { is_expected.to be true }
    end

    context 'when user does not have summary access' do
      let(:authorization_request) { create(:authorization_request, :api_particulier, :validated, applicant: user) }
      let(:another_user) { create(:user) }
      let(:user_context) { UserContext.new(another_user) }

      before do
        fc_auth = create(:authorization,
          request: authorization_request,
          authorization_request_class: 'AuthorizationRequest::FranceConnect',
          parent_authorization_id: authorization_request.latest_authorization.id)
        link_fc_authorization_to_request(authorization_request, fc_auth)
      end

      it { is_expected.to be false }
    end
  end

  describe 'visibility for an applicant created through the API' do
    let(:api_applicant) do
      ProvisionApplicantFromAPI.call(
        applicant_params: { email: 'api-applicant@example.com', given_name: 'Jeanne', family_name: 'Martin' },
        siret: '21920023500014'
      ).applicant
    end
    let(:organization) { api_applicant.organizations.sole }
    let!(:colleague_request) { create(:authorization_request, :api_entreprise, organization:) }

    before { api_applicant.organizations_users.sole.set_as_current! }

    context 'when the organization link is still unverified' do
      it 'denies the summary of a colleague request' do
        expect(described_class.new(UserContext.new(api_applicant), colleague_request).summary?).to be false
      end
    end

    context 'when the organization link has been verified' do
      before { api_applicant.organizations_users.sole.update!(verified: true) }

      it 'allows the summary of a colleague request' do
        expect(described_class.new(UserContext.new(api_applicant), colleague_request).summary?).to be true
      end
    end
  end

  describe 'summary of a wallet registry request for one of its contacts' do
    let(:contact) { create(:user) }

    def summary_for_contact(state)
      request = create(:authorization_request, :registre_wallet, state, contact_technique_email: contact.email)

      described_class.new(UserContext.new(contact), request).summary?
    end

    it 'is allowed while the request is a draft, like every other form' do
      expect(summary_for_contact(:draft)).to be true
    end

    it 'is allowed once the request is submitted' do
      expect(summary_for_contact(:submitted)).to be true
    end
  end
end
