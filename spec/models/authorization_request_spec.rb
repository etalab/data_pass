RSpec.describe AuthorizationRequest do
  describe '#formatted_id' do
    subject { authorization_request.formatted_id }

    let(:authorization_request) { create(:authorization_request, :api_entreprise) }

    it { is_expected.to eq("D#{authorization_request.id}") }
  end

  describe '.find' do
    let!(:authorization_request) { create(:authorization_request, :api_entreprise) }

    it 'finds by numeric ID' do
      expect(described_class.find(authorization_request.id)).to eq(authorization_request)
    end

    it 'finds by prefixed ID (D123)' do
      expect(described_class.find("D#{authorization_request.id}")).to eq(authorization_request)
    end

    it 'finds by lowercase prefixed ID (d123)' do
      expect(described_class.find("d#{authorization_request.id}")).to eq(authorization_request)
    end
  end

  describe '.search_by_query' do
    subject { described_class.search_by_query(query) }

    let!(:authorization_request) { create(:authorization_request, :api_entreprise) }

    context 'with a numeric ID' do
      let(:query) { authorization_request.id.to_s }

      it { is_expected.to include(authorization_request) }
    end

    context 'with a prefixed ID (D123)' do
      let(:query) { "D#{authorization_request.id}" }

      it { is_expected.to include(authorization_request) }
    end

    context 'with a lowercase prefixed ID (d123)' do
      let(:query) { "d#{authorization_request.id}" }

      it { is_expected.to include(authorization_request) }
    end
  end

  describe '#required_consents' do
    subject { authorization_request.required_consents }

    context 'with a type that requires terms of service and data protection officer information' do
      let(:authorization_request) { build(:authorization_request, :api_entreprise) }

      it { is_expected.to eq(%i[terms_of_service_accepted data_protection_officer_informed]) }
    end

    context 'with a type that has an extra checkbox' do
      let(:authorization_request) { build(:authorization_request, :api_r2p_production) }

      it { is_expected.to include(:dpd_homologation_checkbox) }
    end

    context 'with a type that has no terms of service' do
      let(:authorization_request) { build(:authorization_request, :api_entreprise) }

      before { allow(authorization_request).to receive(:cgu_required?).and_return(false) }

      it { is_expected.not_to include(:terms_of_service_accepted) }
    end
  end

  describe 'factories' do
    it 'saves the authorization request with state submitted and then changes it to draft' do
      authorization_request = build(:authorization_request, :api_entreprise, state: 'submitted')
      authorization_request.save!
      authorization_request.state = 'draft'
      authorization_request.save!

      expect(authorization_request.state).to eq('draft')
    end

    it 'has a valid reopened factory' do
      authorization_request = create(:authorization_request, :api_entreprise, :reopened)

      expect(authorization_request).to be_reopening
    end

    it 'has a valid reopened and submitted factory' do
      authorization_request = create(:authorization_request, :api_entreprise, :reopened_and_submitted)

      expect(authorization_request).to be_reopening
      expect(authorization_request.state).to eq('submitted')
    end

    it 'has a validated factory which creates an authorization' do
      authorization_request = create(:authorization_request, :api_entreprise, :validated)

      expect(authorization_request).to be_validated
      expect(authorization_request.latest_authorization).to be_a(Authorization)
    end

    describe 'with an authorization definition which has a previous stage, in whatever stage' do
      it 'creates an authorization to one of the previous stage' do
        authorization_request = create(:authorization_request, :api_impot_particulier_production, :draft)

        expect(authorization_request.latest_authorization.authorization_request_class).to eq('AuthorizationRequest::APIImpotParticulierSandbox')
      end
    end
  end

  describe '#access_link' do
    subject { authorization_request.access_link }

    let(:authorization_request) { create(:authorization_request, definition_key, external_provider_id:) }
    let(:external_provider_id) { 'some_token' }

    context 'with a simple access link' do
      let(:definition_key) { :hubee_cert_dc }

      it { is_expected.to eq 'https://portail.hubee.numerique.gouv.fr' }

      context 'with an empty external_provider_id' do
        let(:external_provider_id) { nil }

        it { is_expected.to be_nil }
      end
    end

    context 'with an interpolated access link' do
      let(:definition_key) { :api_entreprise }

      it { is_expected.to eq 'https://entreprise.api.gouv.fr/compte/jetons/some_token' }

      context 'with an empty external_provider_id' do
        let(:external_provider_id) { nil }

        it { is_expected.to be_nil }
      end
    end

    context 'with an empty access link' do
      let(:definition_key) { :api_scolarite }

      it { is_expected.to be_nil }
    end
  end

  describe 'normalize on attributes' do
    subject(:authorization_request) { build(:authorization_request, :api_entreprise, intitule: "  #{valid_intitule} ", contact_technique_email: "  #{valid_contact_technique_email.capitalize}") }

    let(:valid_intitule) { 'valid intitule' }
    let(:valid_contact_technique_email) { 'tech@gouv.fr' }

    it 'strips attributes on save, downcase email' do
      authorization_request.save!

      expect(authorization_request.intitule).to eq(valid_intitule)
      expect(authorization_request.contact_technique_email).to eq(valid_contact_technique_email)
    end
  end

  describe 'html sanitization' do
    subject(:authorization_request) { build(:authorization_request, :api_entreprise, intitule: '"hello" <script>alert("XSS")</script>') }

    it 'removes HTML tags on write' do
      expect(authorization_request.intitule).to eq('"hello" alert("XSS")')
    end
  end

  describe 'destroy' do
    subject(:destroy) { authorization_request.destroy }

    context 'when the request has no event' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated) }

      before { authorization_request.events_without_bulk_update.destroy_all }

      it 'destroys the request and its records without db constraint error' do
        destroy

        expect(described_class.exists?(authorization_request.id)).to be(false)
      end
    end

    context 'when the request has events' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :submitted) }
      let!(:submit_event) { create(:authorization_request_event, :submit, authorization_request:) }

      it 'refuses to destroy it and keeps its journal' do
        expect { destroy }.to raise_error(ActiveRecord::DeleteRestrictionError)

        expect(AuthorizationRequestEvent.exists?(submit_event.id)).to be(true)
        expect(AuthorizationRequestChangelog.exists?(submit_event.entity_id)).to be(true)
      end

      it 'refuses before any dependent association is destroyed, whatever their declaration order' do
        first_destroy_callback = described_class._destroy_callbacks.find { |callback| callback.kind == :before }

        expect(first_destroy_callback.filter).to eq(:refuse_destruction_with_journal)
      end
    end
  end

  describe '#contact_types_for' do
    subject { authorization_request.contact_types_for(user) }

    let(:user) { create(:user) }
    let(:authorization_request) { create(:authorization_request, data: { 'contact_test_email' => contact_email, 'contact_lol_email' => contact_email, 'whatever' => user.email }) }

    context 'when user is a valid contact' do
      let(:contact_email) { user.email }

      it { is_expected.to eq(%w[contact_test contact_lol]) }
    end

    context 'when user is not a valid contact' do
      let(:contact_email) { 'what@ever.fr' }

      it { is_expected.to eq([]) }
    end
  end

  describe 'archive event' do
    subject(:archive) { authorization_request.archive }

    let(:authorization_request) { create(:authorization_request, :api_entreprise, state: 'draft') }

    it 'archives the authorization request' do
      expect {
        archive
      }.to change { authorization_request.reload.state }.from('draft').to('archived')
    end
  end

  describe 'archive conditions' do
    subject { authorization_request.can_archive? }

    context 'when authorization request has at least one authorization' do
      let(:authorization_request) { create(:authorization, state:).request }

      context 'when authorization is active' do
        let(:state) { 'active' }

        it { is_expected.to be_falsey }
      end
    end

    context 'when authorization request has no authorizations' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, state:) }

      context 'when authorization request is in draft state' do
        let(:state) { 'draft' }

        it { is_expected.to be_truthy }
      end

      context 'when authorization request is in submitted state' do
        let(:state) { 'submitted' }

        it { is_expected.to be_falsey }
      end

      context 'when authorization request is in request changes state' do
        let(:state) { 'changes_requested' }

        it { is_expected.to be_falsey }
      end

      context 'when authorization request is in refused state' do
        let(:state) { 'refused' }

        it { is_expected.to be_truthy }
      end
    end
  end

  describe 'save context' do
    subject(:save_authorization_request) { authorization_request.save(context:) }

    context 'when context is not provided' do
      let(:context) { nil }

      context 'when authorization request is not entire filled' do
        let(:authorization_request) { build(:authorization_request, :api_entreprise) }

        it { is_expected.to be_truthy }
      end
    end

    context 'when context is `review`' do
      let(:context) { :review }

      context 'when authorization request is not entire filled' do
        let(:authorization_request) { build(:authorization_request, :api_entreprise) }

        it { is_expected.to be_falsey }
      end

      context 'when authorization request is entire filled without terms' do
        let(:authorization_request) { build(:authorization_request, :api_entreprise, fill_all_attributes: true) }

        before do
          authorization_request.update!(terms_of_service_accepted: false)
        end

        it { is_expected.to be_truthy }
      end
    end

    context 'when context is `submit`' do
      let(:context) { :submit }

      context 'when authorization request is not entire filled' do
        let(:authorization_request) { build(:authorization_request, :api_entreprise) }

        it { is_expected.to be_falsey }
      end

      context 'when authorization request is entire filled without terms' do
        let(:authorization_request) { build(:authorization_request, :api_entreprise, fill_all_attributes: true) }

        before do
          authorization_request.update!(terms_of_service_accepted: false)
        end

        it { is_expected.to be_falsey }
      end

      context 'when authorization request is entire filled with terms' do
        let(:authorization_request) { build(:authorization_request, :api_entreprise, fill_all_attributes: true) }

        it { is_expected.to be_truthy }
      end
    end
  end

  describe 'contact email validation' do
    subject(:authorization_request) { build(:authorization_request, :api_entreprise, fill_all_attributes: true, contact_metier_email: email) }

    let(:email) { generate(:email) }

    describe 'without validation context' do
      it { is_expected.to be_valid }
    end

    describe 'with submit validation context' do
      it { is_expected.to be_valid(:submit) }
    end

    describe 'with an email with an invalid format' do
      let(:email) { 'not-an-email' }

      it { is_expected.not_to be_valid(:submit) }
    end
  end

  describe 'unicity of authorization request validation' do
    subject(:authorization_request) { build(:authorization_request, :hubee_cert_dc, organization:) }

    let(:organization) { create(:organization) }

    context 'when an authorization request already exists for the same organization' do
      before do
        create(:authorization_request, :hubee_cert_dc, organization:)
      end

      it { is_expected.not_to be_valid }
    end

    context 'when an authorization request already exists for the same organization but is archived' do
      before do
        create(:authorization_request, :hubee_cert_dc, :archived, organization:)
      end

      it { is_expected.to be_valid }
    end

    context 'when there is no authorization request for the same organization' do
      it { is_expected.to be_valid }
    end
  end

  describe 'copy behaviour' do
    subject!(:authorization_request_copy) do
      create(:authorization_request, :api_entreprise, copied_from_request: authorization_request)
    end

    let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated) }

    it { expect(authorization_request_copy.copied_from_request).to eq(authorization_request) }
    it { expect(authorization_request.copies).to include(authorization_request_copy) }
  end

  describe '#legacy_scope_values' do
    subject { authorization_request.legacy_scope_values }

    context 'when authorization has scopes not referenced within the definition' do
      let(:authorization_request) do
        authorization_request = create(:authorization_request, :api_entreprise)
        authorization_request.data['scopes'] = %w[old_scope1 old_scope2 unites_legales_etablissements_insee]
        authorization_request.save!
        authorization_request
      end

      it { is_expected.to eq(%w[old_scope1 old_scope2]) }
    end
  end

  describe 'scopes config behaviour' do
    describe '#available_scopes' do
      subject(:available_scopes) { authorization_request.available_scopes }

      context 'without config' do
        let(:authorization_request) { create(:authorization_request, :api_entreprise) }

        it { expect(available_scopes.map(&:value)).to match_array(authorization_request.definition.scopes.map(&:value)) }
      end

      context 'with displayed config on form' do
        let(:authorization_request) { create(:authorization_request, :api_particulier_familea) }

        it { expect(available_scopes.map(&:value)).to match_array(%w[cnaf_quotient_familial cnaf_allocataires cnaf_enfants cnaf_adresse]) }
      end
    end

    describe '#disabled_scopes' do
      subject(:disabled_scopes) { authorization_request.disabled_scopes }

      context 'without config' do
        let(:authorization_request) { create(:authorization_request, :api_entreprise) }

        it { is_expected.to be_empty }
      end

      context 'with disabled scopes config on form' do
        let(:authorization_request) { create(:authorization_request, :api_particulier_familea) }

        it { expect(disabled_scopes.map(&:value)).to contain_exactly('cnaf_quotient_familial') }
      end
    end
  end

  describe 'cadre_juridique_url validation' do
    subject(:authorization_request) do
      authorization_request = create(:authorization_request, :api_entreprise, :changes_requested)
      authorization_request.cadre_juridique_url = url
      authorization_request
    end

    context 'with a valid url' do
      let(:url) { 'https://example.com' }

      it { is_expected.to be_valid(:submit) }
    end

    context 'with a valid url without schema' do
      let(:url) { 'www.example.com' }

      it { is_expected.to be_valid(:submit) }
    end

    context 'with an invalid url' do
      let(:url) { 'invalid_url' }

      it { is_expected.not_to be_valid(:submit) }
    end
  end

  describe '#bulk_updates' do
    subject(:bulk_updates) { authorization_request.bulk_updates }

    let(:authorization_request) { create(:authorization_request, :api_entreprise, created_at: 1.week.ago) }

    let!(:invalid_bulk_update_different_uid) { create(:bulk_authorization_request_update, authorization_definition_uid: 'api_particulier') }
    let!(:invalid_bulk_update_old_date) { create(:bulk_authorization_request_update, authorization_definition_uid: 'api_entreprise', application_date: 2.weeks.ago.to_date) }
    let!(:valid_bulk_update) { create(:bulk_authorization_request_update, authorization_definition_uid: 'api_entreprise', application_date: 2.days.ago.to_date) }

    it { is_expected.to contain_exactly(valid_bulk_update) }
  end

  describe '.with_scopes_intersecting' do
    subject { AuthorizationRequest::HubEEDila.with_scopes_intersecting(scopes) }

    let(:scopes) { %w[etat_civil depot_dossier_pacs] }

    let!(:valid_authorization_request_with_one_scope) { create(:authorization_request, :hubee_dila, scopes: %w[etat_civil]) }
    let!(:valid_authorization_request_with_more_scopes) { create(:authorization_request, :hubee_dila, scopes: %w[etat_civil depot_dossier_pacs je_change_de_coordonnees]) }
    let!(:invalid_authorization_request) { create(:authorization_request, :hubee_dila, scopes: %w[je_change_de_coordonnees]) }

    it { is_expected.to contain_exactly(valid_authorization_request_with_one_scope, valid_authorization_request_with_more_scopes) }
  end

  describe '#latest_authorizations_of_each_stage' do
    subject { authorization_request.latest_authorizations_of_each_stage }

    let(:authorization_request) { create(:authorization_request, :api_impot_particulier_production, :validated) }
    let(:sandbox_authorization) { authorization_request.authorizations.find_by(authorization_request_class: 'AuthorizationRequest::APIImpotParticulierSandbox') }
    let(:production_authorization) { authorization_request.authorizations.find_by(authorization_request_class: 'AuthorizationRequest::APIImpotParticulier') }

    it { is_expected.to contain_exactly(sandbox_authorization, production_authorization) }

    context 'when there is a newer sandbox authorization' do
      let!(:new_sandbox_authorization) { create(:authorization, request: authorization_request, authorization_request_class: 'AuthorizationRequest::APIImpotParticulierSandbox', created_at: Date.tomorrow) }

      it { is_expected.to contain_exactly(new_sandbox_authorization, production_authorization) }
    end
  end

  describe '#latest_authorization_of_class' do
    subject { authorization_request.latest_authorization_of_class(request_class) }

    let(:authorization_request) { create(:authorization_request, :api_impot_particulier_production, :validated) }
    let(:sandbox_authorization) { authorization_request.authorizations.find_by(authorization_request_class: 'AuthorizationRequest::APIImpotParticulierSandbox') }
    let(:production_authorization) { authorization_request.authorizations.find_by(authorization_request_class: 'AuthorizationRequest::APIImpotParticulier') }

    context 'with production class' do
      let(:request_class) { 'AuthorizationRequest::APIImpotParticulier' }

      it { is_expected.to eq(production_authorization) }
    end

    context 'with sandbox class' do
      let(:request_class) { 'AuthorizationRequest::APIImpotParticulierSandbox' }

      it { is_expected.to eq(sandbox_authorization) }

      context 'when there is a newer sandbox authorization' do
        let!(:new_sandbox_authorization) { create(:authorization, request: authorization_request, authorization_request_class: request_class, created_at: Date.tomorrow) }

        it { is_expected.to eq(new_sandbox_authorization) }
      end
    end
  end

  describe '#can_cancel_next_stage?' do
    subject { authorization_request.can_cancel_next_stage? }

    context 'when production request comes from a validated sandbox' do
      let(:authorization_request) { create(:authorization_request, :api_sfip_production, :submitted) }

      it { is_expected.to be(true) }
    end

    context 'when production request was created through an editor form' do
      let(:authorization_request) { create(:authorization_request, :api_sfip_editeur, :submitted) }

      it { is_expected.to be(false) }
    end

    context 'when editor request is reopened with only a production authorization' do
      let(:authorization_request) { create(:authorization_request, :api_sfip_editeur, :reopened) }

      it { is_expected.to be(false) }
    end

    context 'when production request is validated' do
      let(:authorization_request) { create(:authorization_request, :api_sfip_production, :validated) }

      it { is_expected.to be(false) }
    end
  end

  describe '#reopening?' do
    subject { authorization_request.reopening? }

    context 'with single stage authorization definition' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, state: state, reopened_at: 1.hour.ago) }

      context 'when there is already been validated' do
        before do
          authorization_request.update!(last_validated_at: 1.minute.ago)
        end

        context 'when state is validated' do
          let(:state) { 'validated' }

          it { is_expected.to be_falsey }
        end

        context 'when state is revoked' do
          let(:state) { 'revoked' }

          it { is_expected.to be_falsey }
        end

        context 'when state is not validated nor revoked' do
          let(:state) { 'submitted' }

          it { is_expected.to be_truthy }
        end
      end

      context 'when there is no authorization attached to this request' do
        context 'when state is validated' do
          let(:state) { 'validated' }

          it { is_expected.to be_falsey }
        end

        context 'when state is revoked' do
          let(:state) { 'revoked' }

          it { is_expected.to be_falsey }
        end

        context 'when state is not validated nor revoked' do
          let(:state) { 'submitted' }

          it { is_expected.to be_falsey }
        end
      end
    end

    context 'with multiple stage authorization definition' do
      let(:authorization_request) { create(:authorization_request, :api_impot_particulier_sandbox, state: state) }

      context 'when request is in sandbox stage' do
        context 'when there is no authorization' do
          context 'when it is not validated nor revoked' do
            let(:state) { 'submitted' }

            it { is_expected.to be_falsey }
          end
        end

        context 'when there is one sandbox authorization' do
          before do
            create(:authorization, request: authorization_request, authorization_request_class: authorization_request.type)
          end

          context 'when it is not validated nor revoked' do
            let(:state) { 'submitted' }

            it { is_expected.to be_truthy }
          end
        end

        context 'when there is one sandbox and production authorization' do
          before do
            create(:authorization, request: authorization_request, authorization_request_class: authorization_request.type)
            create(:authorization, request: authorization_request, authorization_request_class: 'AuthorizationRequest::APIImpotParticulier')
          end

          context 'when it is validated' do
            let(:state) { 'validated' }

            it { is_expected.to be_falsey }
          end

          context 'when it is revoked' do
            let(:state) { 'revoked' }

            it { is_expected.to be_falsey }
          end

          context 'when it is not validated nor revoked' do
            let(:state) { 'submitted' }

            it { is_expected.to be_truthy }
          end
        end
      end

      context 'when request is in production stage' do
        let(:authorization_request) { create(:authorization_request, :api_impot_particulier_production, state: state) }

        context 'when there is no authorization' do
          context 'when it is not validated nor revoked' do
            let(:state) { 'submitted' }

            it { is_expected.to be_falsey }
          end

          context 'when it is validated' do
            let(:state) { 'validated' }

            it { is_expected.to be_falsey }
          end
        end

        context 'when there is one production authorization' do
          before do
            create(:authorization, request: authorization_request, authorization_request_class: authorization_request.type)
          end

          context 'when it is not validated nor revoked' do
            let(:state) { 'submitted' }

            it { is_expected.to be_truthy }
          end

          context 'when it is validated' do
            let(:state) { 'validated' }

            it { is_expected.to be_falsey }
          end
        end
      end
    end
  end

  describe '#france_connect_authorizations' do
    subject { authorization_request.france_connect_authorizations }

    let(:organization) { create(:organization) }

    context 'when linked by france_connect_authorization_id in data' do
      let(:fc_authorization_request) { create(:authorization_request, :france_connect, :validated, organization:) }
      let(:fc_authorization) { fc_authorization_request.latest_authorization }
      let(:authorization_request) do
        create(:authorization_request, :api_droits_cnam, :validated, organization:).tap do |ar|
          ar.update!(data: ar.data.merge('france_connect_authorization_id' => fc_authorization.id.to_s))
        end
      end

      it { is_expected.to contain_exactly(fc_authorization) }
    end

    context 'when linked by france_connect_authorization_id (auto-generated)' do
      let(:authorization_request) { create(:authorization_request, :api_particulier, :validated, modalities: %w[france_connect], organization:) }
      let!(:fc_child_authorization) do
        create(:authorization,
          request: authorization_request,
          authorization_request_class: 'AuthorizationRequest::FranceConnect',
          parent_authorization_id: authorization_request.latest_authorization.id)
      end

      before do
        authorization_request.update!(
          data: authorization_request.data.merge('france_connect_authorization_id' => fc_child_authorization.id.to_s)
        )
      end

      it { is_expected.to contain_exactly(fc_child_authorization) }
    end

    context 'when no FC link exists' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated, organization:) }

      it { is_expected.to be_empty }
    end
  end

  describe '#france_connected_authorizations' do
    subject { authorization_request.france_connected_authorizations }

    let(:organization) { create(:organization) }

    context 'when FC request without referencing authorizations' do
      let(:authorization_request) { create(:authorization_request, :france_connect, :validated, organization:) }

      it { is_expected.to be_empty }
    end

    context 'when FC request with referencing authorizations via data' do
      let(:authorization_request) { create(:authorization_request, :france_connect, :validated, organization:) }
      let(:fc_authorization) { authorization_request.latest_authorization }
      let!(:api_authorization_request) do
        create(:authorization_request, :api_droits_cnam, :validated, organization:).tap do |ar|
          link_fc_authorization_to_request(ar, fc_authorization)
        end
      end

      it { is_expected.to contain_exactly(api_authorization_request.latest_authorization) }
    end

    context 'when auto-generated FC request finds its APIP parent via data' do
      let(:authorization_request) { create(:authorization_request, :france_connect, :validated, organization:) }
      let(:fc_authorization) { authorization_request.latest_authorization }
      let!(:apip_request) do
        create(:authorization_request, :api_particulier, :validated, organization:).tap do |ar|
          link_fc_authorization_to_request(ar, fc_authorization)
        end
      end

      it { is_expected.to contain_exactly(apip_request.latest_authorization) }
    end
  end

  describe 'all_terms_accepted validation' do
    context 'when API has cgu_link' do
      let(:authorization_request) do
        build(:authorization_request, :api_entreprise,
          fill_all_attributes: true,
          terms_of_service_accepted: false)
      end

      it 'is invalid on submit' do
        expect(authorization_request).not_to be_valid(:submit)
      end
    end

    context 'when API has no cgu_link' do
      let(:authorization_request) do
        build(:authorization_request, :api_gunenv,
          fill_all_attributes: true,
          terms_of_service_accepted: false)
      end

      it 'is valid on submit if other terms are accepted' do
        expect(authorization_request).to be_valid(:submit)
      end
    end
  end

  describe '.unread_messages_from_applicant_counts_for' do
    it 'returns empty hash for blank records' do
      expect(described_class.unread_messages_from_applicant_counts_for([])).to eq({})
    end

    it 'returns id => count for each record using a single Redis MGET' do
      ar1 = create(:authorization_request, :api_entreprise)
      ar2 = create(:authorization_request, :api_entreprise)
      SendMessageToInstructors.call(
        authorization_request: ar1,
        user: ar1.applicant,
        message_params: { body: 'Hello' }
      )
      SendMessageToInstructors.call(
        authorization_request: ar1,
        user: ar1.applicant,
        message_params: { body: 'Again' }
      )

      result = described_class.unread_messages_from_applicant_counts_for([ar1, ar2])

      expect(result[ar1.id]).to eq(2)
      expect(result[ar2.id]).to eq(0)
    end
  end

  describe '#formulaire_qf?' do
    subject { build(:authorization_request, :api_entreprise).formulaire_qf? }

    it { is_expected.to be(false) }
  end

  describe '#hubee_file_retention_notice?' do
    subject { build(:authorization_request, :api_entreprise).hubee_file_retention_notice? }

    it { is_expected.to be(false) }
  end
end
