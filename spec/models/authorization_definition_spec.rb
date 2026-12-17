RSpec.describe AuthorizationDefinition do
  describe '.all' do
    it 'returns a list of all authorizations definition' do
      expect(described_class.all).to be_all { |a| a.is_a? AuthorizationDefinition }
    end

    context 'with DB records' do
      let(:db_definition) do
        described_class.build('mon_api', name: 'Mon API', description: 'Une API de test', kind: 'api', blocks: [], features: {})
      end

      before do
        allow(described_class).to receive(:db_records).and_return([db_definition])
        described_class.reset!
      end

      after { described_class.reset! }

      it 'includes YAML definitions' do
        expect(described_class.all.map(&:id)).to include('api_entreprise')
      end

      it 'includes DB definitions' do
        expect(described_class.all.map(&:id)).to include('mon_api')
      end

      it 'returns AuthorizationDefinition instances for DB records' do
        expect(described_class.all.find { |d| d.id == 'mon_api' }).to be_a(described_class)
      end
    end
  end

  describe '.where' do
    context 'when filtering by exact match' do
      it 'returns definitions that match the exact value with id attribute' do
        result = described_class.where(id: 'api_entreprise')
        expect(result.map(&:id)).to eq ['api_entreprise']
      end

      it 'returns definitions that match the provider with name attribute' do
        result = described_class.where(name: 'API Entreprise')
        expect(result.map(&:name)).to eq ['API Entreprise']
      end
    end

    context 'when filtering by array inclusion' do
      it 'returns definitions when the attribute value is included in the provided array' do
        definition_ids = %w[api_entreprise api_particulier]
        result = described_class.where(id: definition_ids)

        expect(result.map(&:id)).to match_array(definition_ids)
      end
    end

    context 'when filtering by authorization_request_class' do
      it 'returns definitions that match the authorization_request_class as a string for exact match' do
        result = described_class.where(authorization_request_class: 'AuthorizationRequest::APIEntreprise')
        expect(result.map(&:id)).to eq ['api_entreprise']
      end

      it 'returns definitions that match the authorization_request_class as a string for array inclusion' do
        result = described_class.where(authorization_request_class: %w[AuthorizationRequest::APIEntreprise AuthorizationRequest::APIImpotParticulier])
        expect(result.map(&:id)).to match_array(%w[api_entreprise api_impot_particulier])
      end
    end

    context 'when filtering by multiple criteria' do
      it 'returns definitions that match all criteria' do
        result = described_class.where(
          authorization_request_class: %w[AuthorizationRequest::APIImpotParticulier AuthorizationRequest::APIEntreprise],
          id: 'api_impot_particulier'
        )
        expect(result.map(&:id)).to eq ['api_impot_particulier']
      end
    end

    context 'when filtering with empty parameters' do
      it 'returns all definitions when given empty hash' do
        result = described_class.where({})

        expect(result.map(&:id)).to match_array(described_class.all.map(&:id))
      end
    end

    context 'when filtering by non-existent attribute' do
      it 'raises an error when trying to access non-existent attribute' do
        expect {
          described_class.where(non_existent_attribute: 'value')
        }.to raise_error(NoMethodError)
      end
    end
  end

  describe '.find' do
    context 'with a DB record' do
      let(:db_definition) do
        described_class.build('mon_api', name: 'Mon API', blocks: [], features: {})
      end

      before do
        allow(described_class).to receive(:db_records).and_return([db_definition])
        described_class.reset!
      end

      after { described_class.reset! }

      it 'finds a DB definition by uid' do
        result = described_class.find('mon_api')
        expect(result.id).to eq('mon_api')
        expect(result.name).to eq('Mon API')
      end
    end
  end

  describe '.find_by' do
    it 'returns the definition when one is found' do
      result = described_class.find_by(id: 'api_entreprise')
      expect(result.id).to eq('api_entreprise')
    end

    it 'returns the first definition when multiple definitions are found' do
      result = described_class.find_by(id: %w[api_entreprise api_particulier])
      expect(result.id).to eq('api_entreprise')
    end

    it 'returns nil when no definition is found' do
      expect(described_class.find_by(id: 'non_existent_id')).to be_nil
    end
  end

  describe '.available_forms' do
    subject(:available_forms) { instance.available_forms }

    let(:instance) { described_class.find('api_entreprise') }

    it 'returns a list of all forms' do
      expect(available_forms.count).to be > 0

      expect(available_forms).to be_all do |form|
        form.is_a?(AuthorizationRequestForm) &&
          form.authorization_request_class == AuthorizationRequest::APIEntreprise
      end
    end

    it 'returns the « Demande libre » forms last' do
      default_forms, others = available_forms.partition(&:default)

      expect(default_forms).not_to be_empty, 'fixture sans formulaire « default » — test tautologique'
      expect(others).not_to be_empty, 'fixture sans formulaire non-default — test tautologique'
      expect(available_forms).to eq(others + default_forms)
    end

    context 'with api_ficoba (multiple « Demande libre » variants)' do
      let(:instance) { described_class.find('api_ficoba') }

      it 'pushes all « Demande libre » variants to the end' do
        forms = instance.available_forms
        default_forms = forms.select(&:default)
        expect(default_forms).not_to be_empty
        expect(forms.last(default_forms.count).map(&:name)).to all(start_with('Demande libre'))
      end
    end
  end

  describe '#feature?' do
    let(:instance) { described_class.build('mon_api', name: 'Mon API', blocks: [], features:) }

    context 'when the feature is set within the definition' do
      let(:features) { { messaging: false, instructor_drafts: true } }

      it 'returns the configured value' do
        expect(instance.feature?(:messaging)).to be false
        expect(instance.feature?(:instructor_drafts)).to be true
      end
    end

    context 'when the feature is not set within the definition' do
      let(:features) { {} }

      it 'returns the default of the feature' do
        expect(instance.feature?(:messaging)).to be true
        expect(instance.feature?(:instructor_drafts)).to be false
      end

      it 'keeps the errors of a refused submission in the generic banner' do
        expect(instance.feature?(:submit_errors_in_own_summary)).to be false
      end
    end

    it 'shows the errors of a refused submission within the summary of the wallet registry' do
      expect(described_class.find('registre_wallet').feature?(:submit_errors_in_own_summary)).to be true
    end

    context 'with an unknown feature' do
      let(:features) { {} }

      it 'raises an error' do
        expect { instance.feature?(:unknown_feature) }.to raise_error(KeyError)
      end
    end
  end

  describe '#support_email' do
    it 'is present on each definition' do
      described_class.all.each do |definition|
        expect(definition.support_email).to be_present, "#{definition.id} support email is missing"
      end
    end
  end

  describe '#provider_slug' do
    it 'is present on each definition' do
      described_class.all.each do |definition|
        expect(definition.provider_slug).to be_present, "#{definition.id} provider is missing"
      end
    end
  end

  describe '#editors' do
    subject(:editors) { instance.editors }

    let(:instance) { described_class.find('api_particulier') }

    it 'returns a list of all editors' do
      expect(editors.count).to be > 0

      expect(editors).to be_all do |editor|
        editor.is_a?(ServiceProvider) && editor.editor?
      end
    end

    it 'does not return duplicates' do
      expect(editors.map(&:id)).to eq(editors.map(&:id).uniq)
    end
  end

  describe '#instructors' do
    subject(:instructors) { instance.instructors }

    let(:instance) { described_class.find('api_entreprise') }

    let(:authorization_request) { create(:authorization_request, :api_entreprise) }

    let!(:valid_instructor) { create(:user, :instructor, authorization_request_types: %i[api_entreprise]) }
    let!(:valid_instructor_with_multiple_authorization_type) { create(:user, :instructor, authorization_request_types: %i[api_entreprise api_particulier]) }
    let!(:invalid_instructor) { create(:user, :instructor, authorization_request_types: %i[api_particulier]) }

    it { is_expected.to contain_exactly(valid_instructor, valid_instructor_with_multiple_authorization_type) }
  end

  describe '#next_stage_definition' do
    subject(:next_stage_definition) { instance.next_stage_definition }

    context 'when definition has no stage' do
      let(:instance) { described_class.find('api_entreprise') }

      it { is_expected.to be_nil }
    end

    context 'when definition has stages' do
      let(:instance) { described_class.find('api_impot_particulier_sandbox') }

      it { expect(next_stage_definition.id).to eq('api_impot_particulier') }
    end
  end

  describe '#default_form' do
    subject { definition.default_form }

    let(:definition) { described_class.find(definition_id) }

    context 'when definition has a default form' do
      let(:definition_id) { 'annuaire_des_entreprises' }

      it { is_expected.to eq(AuthorizationRequestForm.find('annuaire-des-entreprises')) }
    end

    context 'when definition has no default form' do
      let(:definition_id) { 'api_sfip_sandbox' }

      it 'takes the first one' do
        expect(subject).to eq(AuthorizationRequestForm.find('api-sfip-sandbox'))
      end
    end
  end

  describe '#blocks_count_with_intro_and_summary' do
    subject { definition.blocks_count_with_intro_and_summary }

    let(:definition) { described_class.find('api_entreprise') }

    it 'returns the total number of steps including intro and summary' do
      expect(subject).to eq(7)
    end
  end

  describe '#default_form returns a « Demande libre » for the 7 APIs previously broken' do
    %w[
      api_ficoba
      api_r2p
      api_indemnites_journalieres_cnam
      france_connect
      api_impot_particulier
      api_infinoe
      api_sfip
    ].each do |defn_id|
      it "#{defn_id} has a « Demande libre » as default_form" do
        expect(described_class.find(defn_id).default_form.name).to start_with('Demande libre')
      end
    end
  end

  describe '#feature? for autosave' do
    it 'disables autosave by default' do
      expect(described_class.find('api_entreprise').feature?(:autosave)).to be false
    end

    it 'enables autosave for the wallet registry' do
      expect(described_class.find('registre_wallet').feature?(:autosave)).to be true
    end
  end

  describe 'wallet registry request features (R8, réunion du 17/11)' do
    let(:definition) { described_class.find('registre_wallet') }

    it 'disables messaging and transfer' do
      expect([definition.feature?(:messaging), definition.feature?(:transfer)]).to eq([false, false])
    end
  end

  describe '#startable_by_applicant with a feature flag' do
    subject { described_class.find('registre_wallet').startable_by_applicant }

    context 'when the environment is production' do
      before { allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new('production')) }

      it { is_expected.to be false }
    end

    context 'when the environment is sandbox' do
      before { allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new('sandbox')) }

      it { is_expected.to be true }
    end

    context 'when the feature flag is unknown' do
      subject { described_class.build('mon_api', name: 'Mon API', blocks: [], features: {}, feature_flag: 'flag_inconnu').startable_by_applicant }

      it { is_expected.to be false }
    end

    it 'only references known feature flags' do
      unknown_flags = described_class.all.map(&:feature_flag).compact_blank.map(&:to_sym) - FeatureFlag::RULES.keys

      expect(unknown_flags).to be_empty
    end
  end

  describe '#wallet_registry?' do
    it 'is true for the wallet registry' do
      expect(described_class.find('registre_wallet')).to be_wallet_registry
    end

    it 'is false for the other definitions' do
      expect(described_class.find('api_entreprise')).not_to be_wallet_registry
    end
  end

  describe 'wallet registry visibility' do
    it 'is absent from the public catalogue' do
      expect(described_class.find('registre_wallet').public).to be false
    end
  end
end
