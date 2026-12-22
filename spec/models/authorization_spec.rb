RSpec.describe Authorization do
  it 'has valid factories' do
    expect(build(:authorization)).to be_valid
  end

  describe '.active' do
    it 'returns only authorizations with state active' do
      active_auth = create(:authorization, state: 'active')
      create(:authorization, state: 'obsolete')
      create(:authorization, state: 'revoked')

      expect(described_class.active).to contain_exactly(active_auth)
    end
  end

  describe '#form' do
    subject { authorization.form }

    context 'when form_uid is present' do
      let(:authorization) { build(:authorization, form_uid: 'api-entreprise') }

      it { is_expected.to be_a(AuthorizationRequestForm) }
      it { expect(subject.uid).to eq('api-entreprise') }
    end

    context 'when form_uid is blank' do
      let(:authorization) { build(:authorization, form_uid: nil) }

      it { is_expected.to be_nil }
    end
  end

  describe 'subclasses' do
    let(:habilitation) { create(:authorization) }
    let(:wallet_registration) { create(:wallet_registration) }

    it 'builds a habilitation by default' do
      expect(described_class.new).to be_a(Habilitation)
      expect(described_class.find(habilitation.id)).to be_a(Habilitation)
    end

    it 'loads a registry authorization as a wallet registration' do
      expect(described_class.find(wallet_registration.id)).to be_a(WalletRegistration)
    end

    it 'scopes each subclass to its own records' do
      expect(Habilitation.all).to contain_exactly(habilitation)
      expect(WalletRegistration.all).to contain_exactly(wallet_registration)
    end

    it 'shares routes, policies and translations with the parent class' do
      expect(WalletRegistration.model_name).to eq(described_class.model_name)
      expect(Habilitation.model_name).to eq(described_class.model_name)
    end
  end

  describe '#formatted_id' do
    subject { authorization.formatted_id }

    let(:authorization) { create(:authorization) }

    it { is_expected.to eq("H#{authorization.id}") }

    context 'when the authorization is a wallet registration' do
      let(:authorization) { create(:wallet_registration) }

      it { is_expected.to eq("E#{authorization.id}") }
    end
  end

  describe '.find' do
    let!(:authorization) { create(:authorization, slug: 'old-slug-backward-compat') }

    it 'finds by numeric ID' do
      expect(described_class.find(authorization.id)).to eq(authorization)
    end

    it 'finds by prefixed ID (H123)' do
      expect(described_class.find("H#{authorization.id}")).to eq(authorization)
    end

    it 'finds a wallet registration by its prefixed ID (E123)' do
      registration = create(:wallet_registration)

      expect(described_class.find("E#{registration.id}")).to eq(registration)
    end

    it 'finds by lowercase prefixed ID (h123)' do
      expect(described_class.find("h#{authorization.id}")).to eq(authorization)
    end

    it 'finds by slug for backward compatibility' do
      expect(described_class.find('old-slug-backward-compat')).to eq(authorization)
    end
  end

  describe 'state machine' do
    it { is_expected.to have_states :active, :obsolete, :revoked }
    it { is_expected.to handle_events :deprecate, :revoke, when: :active }
    it { is_expected.to handle_events :deprecate, :revoke, :rollback_revoke, when: :obsolete }
    it { is_expected.to handle_events :rollback_revoke, when: :revoked }

    describe 'transitions' do
      subject(:authorization) { build(:authorization) }

      it { is_expected.to transition_from :active, :obsolete, to_state: :obsolete, on_event: :deprecate }
      it { is_expected.to transition_from :active, to_state: :revoked, on_event: :revoke }
      it { is_expected.to transition_from :obsolete, to_state: :obsolete, on_event: :revoke }
      it { is_expected.to transition_from :revoked, to_state: :active, on_event: :rollback_revoke }
      it { is_expected.to transition_from :obsolete, to_state: :obsolete, on_event: :rollback_revoke }
    end
  end

  describe '#request_as_validated' do
    subject(:request_as_validated) { authorization.request_as_validated }

    let!(:authorization) { authorization_request.latest_authorization }
    let!(:authorization_request) { create(:authorization_request, authorization_definition_kind, :validated, intitule: 'old intitule', maquette_projet: [Rack::Test::UploadedFile.new('spec/fixtures/dummy.pdf', 'application/pdf')]) }
    let(:authorization_definition_kind) { :api_entreprise }

    it { expect(request_as_validated).to be_a(AuthorizationRequest::APIEntreprise) }

    context 'when linked request is not longer the same type (because of the stage)' do
      let(:authorization_definition_kind) { :api_impot_particulier }

      before do
        authorization.update!(authorization_request_class: 'AuthorizationRequest::APIImpotParticulierSandbox')
      end

      it { expect(request_as_validated).to be_a(AuthorizationRequest::APIImpotParticulierSandbox) }
    end

    context 'when authorization is revoked' do
      before do
        authorization.update!(state: 'revoked')
      end

      it 'has a revoked state' do
        expect(request_as_validated.state).to eq('revoked')
      end
    end

    context 'when applicant has changed on request' do
      let(:new_applicant) { create(:user, current_organization: authorization_request.organization) }
      let!(:old_applicant) { authorization_request.applicant }

      before do
        authorization_request.update!(applicant: new_applicant)
      end

      it 'keeps the original applicant' do
        expect(request_as_validated.applicant).to eq(old_applicant)
      end
    end

    context 'when request has been reopened, with some data changed and a document updated' do
      before do
        organizer = ReopenAuthorization.call(authorization:, user: authorization.applicant)
        raise "ReopenAuthorization failed: #{organizer.error}" unless organizer.success?

        organizer = UpdateAuthorizationRequest.call(
          authorization_request: authorization.request,
          user: authorization.request.applicant,
          authorization_request_params: ActionController::Parameters.new(
            intitule: 'new intitule',
            maquette_projet: [Rack::Test::UploadedFile.new('spec/fixtures/another_dummy.pdf', 'application/pdf')]
          )
        )
        raise "UpdateAuthorizationRequest failed: #{organizer.error}" unless organizer.success?
      end

      it { expect(request_as_validated.id).to eq(authorization.request.id) }
      it { expect(request_as_validated.state).to eq('validated') }

      it 'does not update data nor document' do
        expect(request_as_validated.intitule).to eq('old intitule')
        expect(request_as_validated.maquette_projet).to be_attached
        expect(request_as_validated.maquette_projet.first.filename.to_s).to eq('dummy.pdf')
      end

      it 'does not restore the new document on request' do
        expect(authorization_request.reload.maquette_projet.first.filename.to_s).to eq('another_dummy.pdf')
      end
    end

    context 'when the next stage has been started, resetting terms on the shared request' do
      let(:authorization_definition_kind) { :api_impot_particulier_sandbox }

      before do
        organizer = StartNextAuthorizationRequestStage.call(
          authorization_request: authorization.request,
          user: authorization.applicant
        )
        raise "StartNextAuthorizationRequestStage failed: #{organizer.error}" unless organizer.success?
      end

      it 'keeps the terms accepted on the validated sandbox authorization' do
        expect(AuthorizationRequest.find(authorization.request_id).terms_of_service_accepted).to be false
        expect(request_as_validated.terms_of_service_accepted).to be true
        expect(request_as_validated.data_protection_officer_informed).to be true
      end
    end

    context 'when the definition has no stage' do
      it 'does not touch the terms' do
        authorization.request.update!(terms_of_service_accepted: false, data_protection_officer_informed: false)

        expect(request_as_validated.terms_of_service_accepted).to be false
        expect(request_as_validated.data_protection_officer_informed).to be false
      end
    end
  end

  describe '#latest?' do
    subject { authorization.latest? }

    let!(:authorization) { authorization_request.latest_authorization }
    let!(:authorization_request) { create(:authorization_request, :validated) }

    it { is_expected.to be true }

    context 'when there is a newer authorization' do
      before do
        create(:authorization, request: authorization_request)
      end

      it { is_expected.to be false }
    end

    context 'when the definition has stages and the authorization is sandbox' do
      let!(:authorization_request) { create(:authorization_request, :api_impot_particulier_production, :validated) }
      let!(:authorization) { authorization_request.authorizations.order(created_at: :asc).first }

      context 'when a newer production authorization exists' do
        it { is_expected.to be true }
      end

      context 'when a newer sandbox authorization exists' do
        before do
          create(:authorization, request: authorization_request, authorization_request_class: authorization.authorization_request_class, created_at: Date.tomorrow)
        end

        it { is_expected.to be false }
      end
    end
  end

  describe '#approving_instructor' do
    subject { authorization.approving_instructor }

    let!(:authorization) { create(:authorization) }

    context 'when there is no approving instructor' do
      it { is_expected.to be_nil }
    end

    context 'when there is an approve event' do
      let!(:event) { create(:authorization_request_event, entity: authorization, name: 'approve') }

      it { is_expected.to eq(event.user) }
    end

    context 'when there is several approve events' do
      let!(:events) do
        create_list(:authorization_request_event, 3, entity: authorization, name: 'approve') do |event, index|
          event.update(created_at: Time.zone.now - index.days)
        end
      end

      it { is_expected.to eq(events.first.user) }
    end
  end

  describe 'stage' do
    subject { authorization.stage }

    context 'when there is stages defined' do
      let!(:authorization) { create(:authorization, authorization_request_trait: :api_impot_particulier_production) }

      it { is_expected.to be_a(AuthorizationDefinition::Stage) }
      it { expect(subject.type).to eq('production') }
    end

    context 'when there is no stage defined' do
      let!(:authorization) { create(:authorization, authorization_request_trait: :api_entreprise) }

      it { is_expected.to be_nil }
    end
  end

  describe '#auto_generated?' do
    subject { authorization.auto_generated? }

    let(:authorization) { build(:authorization) }

    context 'when parent_authorization_id is nil' do
      it { is_expected.to be false }
    end

    context 'when parent_authorization_id is present' do
      let(:parent_authorization) { create(:authorization) }
      let(:authorization) { build(:authorization, parent_authorization: parent_authorization) }

      it { is_expected.to be true }
    end
  end

  describe '#reopenable?' do
    subject { authorization.reopenable? }

    let!(:authorization_request) { create(:authorization_request, :validated) }
    let!(:authorization) { authorization_request.latest_authorization }

    context 'when all conditions are met' do
      it { is_expected.to be true }
    end

    context 'when authorization is auto-generated' do
      let(:parent_authorization) { create(:authorization) }

      before do
        authorization.update!(parent_authorization: parent_authorization)
      end

      it { is_expected.to be false }
    end

    context 'when authorization is not latest' do
      before do
        create(:authorization, request: authorization_request)
      end

      it { is_expected.to be false }
    end

    context 'when authorization is not active' do
      before do
        authorization.revoke!
      end

      it { is_expected.to be false }
    end

    context 'when authorization is obsolete' do
      before do
        authorization.deprecate!
      end

      it { is_expected.to be false }
    end

    context 'when request is dirty from v1' do
      before do
        authorization_request.update!(dirty_from_v1: true)
      end

      it { is_expected.to be false }
    end

    context 'when it is a multi-stage authorization, latest production is the current one (latest? is true) and latest is sandbox' do
      let(:authorization_request) { create(:authorization_request, :api_impot_particulier_production, :validated) }
      let!(:latest_sandbox_authorization) { create(:authorization, request: authorization_request, authorization_request_class: 'AuthorizationRequest::APIImpotParticulierSandbox', created_at: Date.tomorrow) }

      it { is_expected.to be false }
    end

    context 'when it is a validated sandbox authorization and production stage is submitted' do
      let(:authorization_request) { create(:authorization_request, :api_impot_particulier_sandbox, :validated) }
      let(:authorization) { authorization_request.latest_authorization }

      before do
        authorization_request.start_next_stage!
        authorization_request.submit!
      end

      it { is_expected.to be false }
    end

    context 'when it is a validated sandbox authorization and production stage is draft' do
      let(:authorization_request) { create(:authorization_request, :api_impot_particulier_sandbox, :validated) }
      let(:authorization) { authorization_request.latest_authorization }

      before do
        authorization_request.start_next_stage!
      end

      it { is_expected.to be false }
    end

    context 'when it is a validated sandbox authorization and production stage is changes_requested' do
      let(:authorization_request) { create(:authorization_request, :api_impot_particulier_sandbox, :validated) }
      let(:authorization) { authorization_request.latest_authorization }

      before do
        authorization_request.start_next_stage!
        authorization_request.submit!
        authorization_request.request_changes!
      end

      it { is_expected.to be false }
    end

    context 'when authorization request is already reopened' do
      let(:authorization_request) { create(:authorization_request, :reopened) }

      it { is_expected.to be false }
    end
  end

  describe '.search_by_query' do
    subject { described_class.search_by_query(query) }

    let!(:habilitation) { create(:authorization, request: create(:authorization_request, :api_entreprise, state: :validated)) }
    let!(:wallet_registration) { create(:wallet_registration) }

    context 'with a prefixed habilitation number' do
      let(:query) { habilitation.formatted_id }

      it { is_expected.to contain_exactly(habilitation) }
    end

    context 'with a prefixed registration number' do
      let(:query) { wallet_registration.formatted_id }

      it { is_expected.to contain_exactly(wallet_registration) }
    end
  end
end
