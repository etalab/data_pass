RSpec.describe AuthorizationRequest::RegistreWallet do
  subject(:authorization_request) { build(:authorization_request, :registre_wallet, organization:, **attributes) }

  let(:siret) { '32816124500027' }
  let(:organization) { create(:organization, siret:) }

  let(:complete_attributes) do
    {
      wallet_privacy_policy_url: 'https://velocite.example/confidentialite',
      wallet_support_email: 'contact@velocite.example',
      wallet_not_registered_elsewhere: true,
    }
  end
  let(:attributes) { complete_attributes }

  def error_messages_for(attribute)
    authorization_request.errors.messages_for(attribute)
  end

  describe 'step « L’organisation » validation' do
    before do
      authorization_request.current_build_step = 'wallet_organization'
      authorization_request.validate
    end

    context 'with every published information filled' do
      it { is_expected.to be_valid }
    end

    context 'without privacy policy nor support channel' do
      let(:attributes) { complete_attributes.merge(wallet_privacy_policy_url: nil, wallet_support_email: nil) }

      it 'lists the two points to fix' do
        expect(authorization_request.errors.attribute_names).to contain_exactly(:wallet_privacy_policy_url, :wallet_support_url)
      end

      it 'asks for at least one support channel, on the first one' do
        expect(error_messages_for(:wallet_support_url)).to eq(['Indiquez au moins un moyen d’assistance : un site, une adresse électronique ou un téléphone. L’usager s’en sert aussi pour demander la suppression de ses données.'])
      end
    end

    context 'with an address that does not start with https://' do
      let(:attributes) { complete_attributes.merge(wallet_website_url: 'http://velocite.example') }

      it 'shows the https message without the attribute name' do
        expect(authorization_request.errors.full_messages_for(:wallet_website_url)).to eq(['Indiquez une adresse qui commence par https://, par exemple https://www.exemple.fr'])
      end
    end

    context 'with an address without a domain extension' do
      let(:attributes) { complete_attributes.merge(wallet_support_url: 'https://velocite') }

      it { expect(error_messages_for(:wallet_support_url)).to be_present }
    end

    context 'with an invalid support email' do
      let(:attributes) { complete_attributes.merge(wallet_support_email: 'contact@velocite.e') }

      it { expect(error_messages_for(:wallet_support_email)).to eq(['Indiquez une adresse électronique valide, par exemple nom@domaine.fr']) }
    end

    context 'without the declaration checked' do
      let(:attributes) { complete_attributes.merge(wallet_not_registered_elsewhere: false) }

      it { expect(error_messages_for(:wallet_not_registered_elsewhere)).to eq(['Cochez cette case pour continuer.']) }
    end

    {
      '04 72 00 00 00' => '04 72 00 00 00',
      '04.72.00.00.00' => '04.72.00.00.00',
      '(04) 72 00 00 00' => '04 72 00 00 00',
      '+33 (0)4 72 00 00 00' => '+33 4 72 00 00 00',
    }.each do |typed, saved|
      context "with the support phone typed as « #{typed} »" do
        let(:attributes) { complete_attributes.merge(wallet_support_phone: typed) }

        it 'accepts it and keeps it normalized' do
          expect([authorization_request.valid?, authorization_request.wallet_support_phone]).to eq([true, saved])
        end
      end
    end

    ['+41 22 000 00 00', '12 34'].each do |typed|
      context "with the support phone typed as « #{typed} »" do
        let(:attributes) { complete_attributes.merge(wallet_support_phone: typed) }

        it { expect(error_messages_for(:wallet_support_phone)).to eq(['Indiquez un numéro de téléphone valide, par exemple 04 72 00 00 00']) }
      end
    end
  end

  describe 'saving a draft within the wizard' do
    let(:authorization_request) { create(:authorization_request, :registre_wallet, organization:, wallet_support_email: 'contact@velocite.example') }

    context 'with empty fields' do
      it 'keeps the draft valid' do
        authorization_request.wallet_privacy_policy_url = nil

        expect(authorization_request.save(context: :save_within_wizard)).to be true
      end
    end

    context 'with a badly formatted value' do
      it 'keeps it as typed, to be fixed later' do
        authorization_request.wallet_website_url = 'http://velocite.example'
        authorization_request.save(context: :save_within_wizard)

        expect(authorization_request.reload.wallet_website_url).to eq('http://velocite.example')
      end
    end
  end

  describe 'error messages' do
    it 'drop the attribute name where the message is a full sentence' do
      expect(authorization_request.errors.full_message(:wallet_website_url, 'Indiquez une adresse')).to eq('Indiquez une adresse')
    end

    it 'keep the attribute name elsewhere, for default messages' do
      expect(authorization_request.errors.full_message(:wallet_support, 'est invalide')).to eq('Assistance aux usagers est invalide')
    end
  end

  describe 'formats at submission' do
    let(:authorization_request) { create(:authorization_request, :registre_wallet, organization:, **complete_attributes) }

    it 'rejects a badly formatted value kept in the draft' do
      authorization_request.wallet_website_url = 'http://velocite.example'

      expect(authorization_request.valid?(:submit)).to be false
    end
  end

  describe 'SIREN of the organization' do
    it 'is read from Sirene' do
      organization.update!(insee_payload: organization.insee_payload.deep_merge('etablissement' => { 'siren' => '999999999' }))

      expect(authorization_request.wallet_siren).to eq('999999999')
    end

    it 'is deduced from the SIRET while Sirene has not answered' do
      organization.update!(insee_payload: nil)

      expect(authorization_request.wallet_siren).to eq('328161245')
    end

    it 'is kept with the identity of a submitted request' do
      AuthorizationRequestIdentity.new(authorization_request).copy_from_organization

      expect(authorization_request.data['identity_siren']).to eq('328161245')
    end
  end

  describe 'identity read from the INSEE data of the organization' do
    context 'with a company (SAS)' do
      it 'is not a public sector body, so its applicant has to be a certified executive' do
        expect([authorization_request.wallet_public_sector?, authorization_request.applicant_capacity]).to eq([false, :executive_verification_required])
      end

      it { expect(authorization_request.wallet_identity_state).to eq(:sirene) }
    end

    context 'with a municipality' do
      let(:siret) { '21920023500014' }

      it 'is a public sector body, with a connected agent' do
        expect([authorization_request.wallet_public_sector?, authorization_request.applicant_capacity]).to eq([true, :public_agent])
      end
    end

    context 'with an industrial and commercial public body (category 4…)' do
      before do
        payload = organization.insee_payload.deep_dup
        payload['etablissement']['uniteLegale']['categorieJuridiqueUniteLegale'] = '4110'
        organization.update!(insee_payload: payload)
      end

      it { expect(authorization_request.wallet_public_sector?).to be true }
    end

    context 'when the INSEE data of the organization changes afterwards' do
      before do
        authorization_request.save!
        organization.update!(insee_payload: organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'denominationUniteLegale' => 'NOUVEAU NOM' } }))
      end

      it 'shows them in the draft' do
        expect(authorization_request.reload.identity_legal_name).to eq('NOUVEAU NOM')
      end
    end

    it 'cannot be changed by the applicant' do
      expect(described_class.extra_attributes).not_to include(:identity_legal_name, :identity_vat_number, :identity_state)
    end
  end

  describe 'step validation according to the identity source' do
    before do
      authorization_request.current_build_step = 'wallet_organization'
      authorization_request.validate
    end

    context 'when the INSEE data is still loading' do
      let(:siret) { '21920023500022' }
      let(:organization) { create(:organization, siret:).tap { |org| org.update!(insee_payload: nil) } }

      it { expect(authorization_request.wallet_identity_state).to eq(:sirene_pending) }

      it 'lets the applicant continue, without asking to type the identity' do
        expect(authorization_request.errors.attribute_names).not_to include(:identity_state, :identity_address)
      end

      it 'refuses the submission until the official identity is retrieved, without a step to correct (RG9)' do
        authorization_request.valid?(:submit)

        expect(authorization_request.errors.details[:base]).to include(error: :wallet_official_identity_awaited)
        expect(WalletRegistry::SummaryAlerts.new(authorization_request).incomplete_steps).not_to include('wallet_organization')
      end
    end

    context 'when Sirene did not answer (no INSEE data)' do
      let(:siret) { '21920023500022' }
      let(:organization) { create(:organization, siret:).tap { |org| org.update!(insee_payload: nil, insee_consecutive_failures: 1) } }

      it { expect(authorization_request.wallet_identity_state).to eq(:sirene_unavailable) }

      it { expect(authorization_request.wallet_identity_retry_reason).to eq(:sirene_unavailable) }

      it 'lets the applicant continue, without asking to type the identity' do
        expect(authorization_request.errors.attribute_names).not_to include(:identity_state, :identity_address)
      end

      it 'refuses the submission until the official identity is retrieved, without a step to correct (RG9)' do
        authorization_request.valid?(:submit)

        expect(authorization_request.errors.details[:base]).to include(error: :wallet_official_identity_awaited)
        expect(WalletRegistry::SummaryAlerts.new(authorization_request).incomplete_steps).not_to include('wallet_organization')
      end
    end

    context 'when the establishment is not diffusible, Sirene giving its address (fixture : forme supposée de la réponse 3.11 privée, non vérifiée sur un vrai SIRET)' do
      let(:siret) { '12345678900023' }

      it { expect(authorization_request.wallet_identity_state).to eq(:non_diffusible) }

      it 'lets the applicant continue, without asking to type the address' do
        expect(authorization_request.errors).to be_empty
      end

      it 'keeps the address, but never as a publishable one' do
        expect(authorization_request.values_at(:identity_address, :wallet_publishable_address)).to eq(['12 rue des Cyclistes, 69003 Lyon 3e Arrondissement', nil])
      end

      it 'can be submitted as far as the address is concerned' do
        authorization_request.valid?(:submit)

        expect(authorization_request.errors.attribute_names).not_to include(:identity_address)
      end
    end

    context 'when the establishment is not diffusible and Sirene withholds its address as « [ND] »' do
      let(:siret) { '12345678900015' }

      it { expect(authorization_request.wallet_identity_retry_reason).to eq(:address_missing) }

      it 'lets the applicant continue, without asking to type the address' do
        expect(authorization_request.errors).to be_empty
      end

      it 'refuses the submission until the address is retrieved (RG9)' do
        authorization_request.valid?(:submit)

        expect(authorization_request.errors.details[:base]).to include(error: :wallet_official_identity_awaited)
      end
    end

    context 'when the establishment is diffusible' do
      let(:siret) { '21920023500014' }

      it 'publishes the address read in Sirene' do
        expect(authorization_request.wallet_publishable_address).to eq('1 place Maurice Gunsbourg, 92140 Clamart')
      end

      it { expect(authorization_request.wallet_identity_retry_reason).to be_nil }

      it 'lets the submission go as far as the official identity is concerned (RG9)' do
        authorization_request.valid?(:submit)

        expect(authorization_request.errors.details[:base]).not_to include(error: :wallet_official_identity_awaited)
      end
    end

    context 'when the establishment is diffusible but run by an individual entrepreneur' do
      let(:siret) { '21920023500014' }
      let(:organization) do
        create(:organization, siret:).tap do |org|
          org.insee_payload['etablissement']['uniteLegale']['categorieJuridiqueUniteLegale'] = '1000'
          org.save!
        end
      end

      it 'keeps the address, but never as a publishable one' do
        expect(authorization_request.values_at(:identity_address, :wallet_publishable_address)).to eq(['1 place Maurice Gunsbourg, 92140 Clamart', nil])
      end
    end
  end

  describe 'saving a draft while Sirene does not answer' do
    let(:organization) { create(:organization, siret: '21920023500022').tap { |org| org.update!(insee_payload: nil) } }
    let(:authorization_request) { create(:authorization_request, :registre_wallet, organization:) }

    it 'keeps the draft valid' do
      expect(authorization_request.save(context: :save_within_wizard)).to be true
    end
  end

  describe '#wallet_commitment_label' do
    let(:organization) { create(:organization, siret: '21920023500022') }

    it 'names the organization when its legal name is known' do
      authorization_request = build(:authorization_request, :registre_wallet, organization:)

      expect(authorization_request.wallet_commitment_label).to eq('Je déclare que COMMUNE DE CLAMART n’est enregistrée comme partie utilisatrice dans aucun autre État de l’Union.')
    end

    it 'speaks of « votre organisation », without the SIRET, while the legal name is not known' do
      authorization_request = build(:authorization_request, :registre_wallet, organization: organization.tap { |org| org.insee_payload = nil })

      expect(authorization_request.wallet_commitment_label).to eq('Je déclare que votre organisation n’est enregistrée comme partie utilisatrice dans aucun autre État de l’Union.')
    end
  end

  describe '#wallet_organization_name' do
    let(:organization) { create(:organization, siret: '21920023500022') }

    it 'prefers the name read in Sirene' do
      authorization_request = build(:authorization_request, :registre_wallet, organization:)

      expect(authorization_request.wallet_organization_name).to eq('COMMUNE DE CLAMART')
    end

    it 'says « votre organisation » rather than a SIRET when no name is known yet' do
      authorization_request = build(:authorization_request, :registre_wallet, organization: organization.tap { |org| org.insee_payload = nil })
      allow(organization).to receive(:denomination).and_return(nil)

      expect(authorization_request.wallet_organization_name).to eq('votre organisation')
    end

    it 'says « votre organisation » rather than « [ND] » when INSEE withholds the name' do
      organization.insee_payload['etablissement']['uniteLegale']['denominationUniteLegale'] = '[ND]'
      authorization_request = build(:authorization_request, :registre_wallet, organization:)

      expect(authorization_request.wallet_organization_name).to eq('votre organisation')
    end
  end

  describe 'capacity of the applicant' do
    let(:user) { create(:user) }
    let(:organization) { create(:organization, siret: '32816124500027') }
    let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:, applicant: user) }

    before { user.add_to_organization(organization).update!(dirigeant_verified_at:) }

    context 'when the applicant is a certified executive of the company' do
      let(:dirigeant_verified_at) { 1.day.ago }

      it { expect(authorization_request.applicant_capacity).to eq(:executive) }
    end

    context 'when the certification of the executive was withdrawn' do
      let(:dirigeant_verified_at) { nil }

      it { expect(authorization_request.applicant_capacity).to eq(:executive_verification_required) }
    end

    context 'with a public organization' do
      let(:organization) { create(:organization, siret: '21920023500014') }
      let(:dirigeant_verified_at) { nil }

      it { expect(authorization_request.applicant_capacity).to eq(:public_agent) }
    end
  end

  describe 'step « Le service »' do
    subject(:authorization_request) { build(:authorization_request, :registre_wallet, organization:, applicant:, **attributes) }

    let(:organization) { create(:organization, siret: '21920023500014') }
    let(:applicant) { create(:user).tap { |user| user.add_to_organization(organization, current: true) } }
    let(:service_attributes) do
      {
        wallet_privacy_policy_url: 'https://www.clamart.fr/confidentialite',
        wallet_support_email: 'contact@clamart.fr',
        wallet_not_registered_elsewhere: true,
        wallet_service_name: 'Vélocité Libre-service',
        wallet_service_identifier: 'libre-service',
        wallet_service_description: 'Location de vélos en libre-service dans la métropole de Lyon.',
        wallet_service_name_proof: [Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/dummy.pdf'), 'application/pdf')],
      }
    end
    let(:attributes) { service_attributes }

    def validate_step
      authorization_request.current_build_step = 'wallet_service'
      authorization_request.validate
    end

    def error_messages_for(attribute)
      authorization_request.errors.messages_for(attribute)
    end

    describe 'name of the request' do
      it 'is the name of the service' do
        expect(authorization_request.name).to eq('Vélocité Libre-service')
      end

      context 'without a service name yet' do
        let(:attributes) { service_attributes.merge(wallet_service_name: nil) }

        it 'is the name of the form' do
          expect(authorization_request.name).to eq('Enregistrement d’une partie utilisatrice')
        end
      end
    end

    describe 'validation of the step' do
      before { validate_step }

      context 'with the three fields filled' do
        it { is_expected.to be_valid }

        it 'declares the service as a service provider' do
          expect(authorization_request.wallet_entitlement).to eq('Service_Provider')
        end

        it 'gives the role as the ETSI URI expected in the registration' do
          expect(authorization_request.wallet_entitlement_uri).to eq('https://uri.etsi.org/19475/Entitlement/Service_Provider')
        end

        it 'declares the service as acting on its own behalf, never as an intermediary' do
          expect(authorization_request.wallet_intermediary?).to be(false)
        end
      end

      context 'with nothing filled' do
        let(:attributes) { service_attributes.merge(wallet_service_name: nil, wallet_service_identifier: nil, wallet_service_description: nil) }

        it 'lists the three fields' do
          expect(authorization_request.errors.attribute_names).to contain_exactly(:wallet_service_name, :wallet_service_identifier, :wallet_service_description)
        end
      end

      context 'with a name absent from the Sirene directory and no proof' do
        let(:attributes) { service_attributes.except(:wallet_service_name_proof) }

        it 'asks for a proof of the name' do
          expect(error_messages_for(:wallet_service_name_proof)).to eq(['Joignez un document qui montre que votre organisation utilise ce nom.'])
        end
      end

      context 'with the enseigne of the establishment as name and no proof' do
        let(:attributes) { service_attributes.except(:wallet_service_name_proof).merge(wallet_service_name: 'Mairie') }

        it { is_expected.to be_valid }

        it 'recognizes the Sirene name it matches' do
          expect(authorization_request.wallet_service_name_sirene_kind).to eq(:enseigne)
        end
      end

      context 'with the legal name in other words and no proof' do
        let(:attributes) { service_attributes.except(:wallet_service_name_proof).merge(wallet_service_name: 'Commune de Clamart') }

        it { is_expected.to be_valid }
      end

      context 'with a name of 51 characters' do
        let(:attributes) { service_attributes.merge(wallet_service_name: 'V' * 51) }

        it 'asks to shorten it, with its length' do
          expect(error_messages_for(:wallet_service_name)).to eq(['Le nom du service compte 51 caractères. Raccourcissez-le à 50 caractères au plus.'])
        end
      end

      context 'with a name of 50 characters' do
        let(:attributes) { service_attributes.merge(wallet_service_name: 'V' * 50) }

        it { is_expected.to be_valid }
      end

      ['Libre-Service', 'libre_service', '-libre', 'libre-', 'libre--service', 'libre service', 'vélo'].each do |identifier|
        context "with the identifier « #{identifier} »" do
          let(:attributes) { service_attributes.merge(wallet_service_identifier: identifier) }

          it 'refuses its format' do
            expect(error_messages_for(:wallet_service_identifier)).to eq(['L’identifiant n’accepte que des lettres minuscules sans accent et des chiffres, avec un seul tiret entre les mots, par exemple libre-service-lyon.'])
          end
        end
      end

      ['test', '.............................', '   ...   !!!   ???   '].each do |description|
        context "with the description « #{description} »" do
          let(:attributes) { service_attributes.merge(wallet_service_description: description) }

          it 'asks for a real description' do
            expect(authorization_request.errors.attribute_names).to include(:wallet_service_description)
          end
        end
      end
    end

    describe 'saving a draft with a badly formatted name' do
      let(:attributes) { service_attributes.merge(wallet_service_name: 'V' * 51) }

      it 'keeps the name as typed, checked when leaving the step' do
        expect(authorization_request.save(context: :save_within_wizard)).to be true

        expect(authorization_request.reload.wallet_service_name).to eq('V' * 51)
      end
    end

    describe 'identifier already used in the organization' do
      def create_other_request(*traits, organization: self.organization, identifier: 'libre-service')
        other_applicant = create(:user).tap { |user| user.add_to_organization(organization, current: true) }
        create(:authorization_request, :registre_wallet, *traits, organization:, applicant: other_applicant, wallet_service_identifier: identifier)
      end

      let(:taken_message) { 'Un service d’un établissement de votre organisation utilise déjà cet identifiant. Ajoutez un mot pour le distinguer, par exemple libre-service-velo.' }

      %i[submitted changes_requested validated].each do |state|
        context "when another request of the organization is #{state} with it" do
          before do
            create_other_request(state)
            validate_step
          end

          it 'refuses the identifier' do
            expect(error_messages_for(:wallet_service_identifier)).to eq([taken_message])
          end
        end
      end

      %i[draft refused archived].each do |state|
        context "when another request of the organization is #{state} with it" do
          before do
            create_other_request(state)
            validate_step
          end

          it { is_expected.to be_valid }
        end
      end

      context 'when another request with another identifier is submitted' do
        before do
          create_other_request(:submitted, identifier: 'autre-service')
          validate_step
        end

        it { is_expected.to be_valid }
      end

      context 'when another establishment of the same SIREN is submitted with it' do
        before do
          create_other_request(:submitted, organization: create(:organization, siret: '21920023500022'))
          validate_step
        end

        it 'refuses the identifier' do
          expect(error_messages_for(:wallet_service_identifier)).to eq([taken_message])
        end
      end

      context 'when an organization with another SIREN uses it' do
        before do
          create_other_request(:submitted, organization: create(:organization, siret: '32816124500027'))
          validate_step
        end

        it { is_expected.to be_valid }
      end

      context 'when the request itself is submitted' do
        subject(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, organization:, applicant:, wallet_service_identifier: 'libre-service') }

        it 'does not compare it with itself' do
          expect(authorization_request.reload).to be_valid
        end
      end

      context 'when a draft only saves' do
        before { create_other_request(:submitted) }

        it 'does not check the identifier yet' do
          authorization_request.save(context: :save_within_wizard)

          expect(authorization_request.errors.full_messages).to be_empty
        end
      end
    end
  end

  describe 'step « Les contacts »' do
    subject(:authorization_request) { create(:authorization_request, :registre_wallet, organization:, applicant:, fill_all_attributes: true) }

    let(:organization) { create(:organization, siret: '21920023500014') }
    let(:applicant) { create(:user, given_name: 'Camille', family_name: 'Martin', email: 'camille.martin@clamart.fr').tap { |user| user.add_to_organization(organization, current: true) } }

    def validate_step(**contact_attributes)
      authorization_request.assign_attributes(contact_attributes)
      authorization_request.validate(:submit)
    end

    def error_types_for(attribute)
      authorization_request.errors.where(attribute).map(&:type)
    end

    it 'asks for three contacts, without job title' do
      expect(described_class.contact_types).to eq(%i[responsable_application contact_technique delegue_protection_donnees])
    end

    it 'lets the applicant fill every contact, the DPO included (RG7)' do
      expect(described_class.contacts).to all(have_attributes(fill_data_with_applicant_data?: true))
    end

    it 'does not ask whether the DPO was informed at submission, like the prototype' do
      expect(authorization_request.required_consents).not_to include(:data_protection_officer_informed)
    end

    it 'is valid with the three contacts filled' do
      validate_step

      expect(authorization_request.errors).to be_empty
    end

    it 'requires every field of every contact but the DPO phone (RG1)' do
      validate_step(**described_class.contact_types.product(%w[family_name given_name email phone_number]).to_h { |type, attribute| [:"#{type}_#{attribute}", ''] })

      expect([authorization_request.errors.count, authorization_request.errors.include?(:delegue_protection_donnees_phone_number)]).to eq([11, false])
    end

    it 'checks the DPO phone format when it is filled (CA8)' do
      validate_step(delegue_protection_donnees_phone_number: '04 72')

      expect(authorization_request.errors.messages_for(:delegue_protection_donnees_phone_number)).to eq(['Indiquez un numéro de téléphone valide, par exemple 04 72 00 00 00'])
    end

    it 'says which field is missing' do
      validate_step(contact_technique_given_name: '')

      expect(authorization_request.errors.messages_for(:contact_technique_given_name)).to eq(['Indiquez le prénom du contact technique.'])
    end

    ['---', ' . , ', '…'].each do |name|
      it "treats « #{name} » as an empty name (RG6)" do
        validate_step(responsable_application_family_name: name)

        expect(authorization_request.errors.messages_for(:responsable_application_family_name)).to eq(['Indiquez le nom du responsable de l’application.'])
      end
    end

    ['camille.martin@', 'camille@clamart.f', 'camille martin@clamart.fr', 'camille@clamart'].each do |email|
      it "refuses the email « #{email} » with one message (RG6)" do
        validate_step(delegue_protection_donnees_email: email)

        expect(authorization_request.errors.messages_for(:delegue_protection_donnees_email)).to eq(['Indiquez une adresse électronique valide, par exemple nom@domaine.fr'])
      end
    end

    ['04 72 00 00 00', '04.72.00.00.00', '04-72-00-00-00', '+33 (0)4 72 00 00 00', '+1 202-555-0143', '0472000000'].each do |phone|
      it "accepts the phone number « #{phone} » (RG6)" do
        validate_step(contact_technique_phone_number: phone)

        expect(error_types_for(:contact_technique_phone_number)).to be_empty
      end
    end

    it 'accepts a phone number typed with non-breaking spaces and keeps it with ordinary spaces (RG6)' do
      validate_step(contact_technique_phone_number: "04\u00A072\u202F00 00\u00A000")

      expect([error_types_for(:contact_technique_phone_number), authorization_request.contact_technique_phone_number]).to eq([[], '04 72 00 00 00'])
    end

    ['04 72', '04 72 00 00 0a', '33+ 4 72 00 00 00', '04 72 00 00 00 poste 12'].each do |phone|
      it "refuses the phone number « #{phone} » (RG6)" do
        validate_step(contact_technique_phone_number: phone)

        expect(authorization_request.errors.messages_for(:contact_technique_phone_number)).to eq(['Indiquez un numéro de téléphone valide, par exemple 04 72 00 00 00'])
      end
    end

    describe 'saving a draft' do
      subject(:authorization_request) { create(:authorization_request, :registre_wallet, organization:, applicant:) }

      it 'keeps an incomplete draft valid (RG8)' do
        authorization_request.contact_technique_family_name = 'Lefèvre'

        expect(authorization_request.save(context: :save_within_wizard)).to be true
      end

      it 'keeps a badly formatted phone number as typed, to be fixed later' do
        authorization_request.contact_technique_phone_number = '04 72'
        authorization_request.save(context: :save_within_wizard)

        expect(authorization_request.reload.contact_technique_phone_number).to eq('04 72')
      end
    end

    it 'mentions a contact who is a DataPass user (CA6, existing mention)' do
      authorization_request.delegue_protection_donnees_email = 'camille.martin@clamart.fr'

      expect(authorization_request.contact_types_for(applicant)).to include('delegue_protection_donnees')
    end
  end

  describe 'validation of the step « Les contacts » with the previous steps incomplete' do
    subject(:authorization_request) { build(:authorization_request, :registre_wallet, organization:) }

    let(:contact_attribute) { /\A(responsable_application|contact_technique|delegue_protection_donnees)_/ }

    it 'lists only the errors of the contacts (RG8)' do
      authorization_request.current_build_step = 'wallet_contacts'
      authorization_request.validate

      expect(authorization_request.errors.attribute_names.map(&:to_s)).to be_present.and all(match(contact_attribute))
    end

    it 'still lists the errors of every step at submission' do
      authorization_request.validate(:submit)

      expect(authorization_request.errors.attribute_names.map(&:to_s)).to include(match(contact_attribute), 'wallet_service_name')
    end
  end

  describe '.wallet_service_name_proof_acceptable?' do
    def uploaded(path, content_type) = Rack::Test::UploadedFile.new(Rails.root.join(path), content_type)

    it 'accepts a PDF under 10 Mo' do
      expect(described_class.wallet_service_name_proof_acceptable?(uploaded('spec/fixtures/dummy.pdf', 'application/pdf'))).to be(true)
    end

    it 'refuses a file of another type' do
      expect(described_class.wallet_service_name_proof_acceptable?(uploaded('spec/fixtures/api_impot_particulier_v1_attributes.json', 'application/json'))).to be(false)
    end

    it 'refuses a PDF of 10 Mo or more' do
      large_pdf = uploaded('spec/fixtures/dummy.pdf', 'application/pdf')
      allow(large_pdf).to receive(:size).and_return(10.megabytes)

      expect(described_class.wallet_service_name_proof_acceptable?(large_pdf)).to be(false)
    end
  end

  describe 'consents asked at submission' do
    it 'asks for the registration policy and the certification of the information, nothing else' do
      expect(authorization_request.required_consents).to eq(%i[wallet_registration_policy_accepted wallet_information_certified])
    end

    context 'when one of the two boxes is not checked' do
      let(:attributes) { complete_attributes.merge(wallet_information_certified: false) }

      it 'refuses the submission' do
        authorization_request.valid?(:submit)

        expect(authorization_request.errors.details[:base]).to include(error: :all_terms_not_accepted)
      end
    end

    context 'when both boxes are checked' do
      let(:attributes) { complete_attributes.merge(wallet_registration_policy_accepted: true, wallet_information_certified: true) }

      it 'accepts the consents' do
        authorization_request.valid?(:submit)

        expect(authorization_request.errors.details[:base]).not_to include(error: :all_terms_not_accepted)
      end
    end
  end

  describe 'submission while the public sector of the organization is still unknown' do
    let(:siret) { '13002526500013' }

    before { organization.insee_payload = organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'categorieJuridiqueUniteLegale' => nil } }) }

    it 'lets the draft be saved' do
      authorization_request.current_build_step = 'wallet_organization'

      authorization_request.validate

      expect(authorization_request.errors.details[:identity_public_sector]).to be_empty
    end

    it 'refuses the submission and points to the step « L’organisation »' do
      authorization_request.valid?(:submit)

      expect(authorization_request.errors.details[:identity_public_sector]).to include(error: :wallet_public_sector_unknown)
      expect(WalletRegistry::SummaryAlerts.new(authorization_request).incomplete_steps).to include('wallet_organization')
    end

    it 'leaves the only message to the identity still loading, which has the same cause' do
      organization.insee_payload = nil

      authorization_request.valid?(:submit)

      expect(authorization_request.errors.details[:identity_public_sector]).to be_empty
    end
  end

  describe 'submission once the organization is closed' do
    let(:siret) { '21920023500014' }

    before do
      payload = organization.insee_payload.deep_dup
      payload['etablissement']['periodesEtablissement'].find { |period| period['dateFin'].nil? }['etatAdministratifEtablissement'] = 'F'
      organization.insee_payload = payload
    end

    it 'lets the draft be saved' do
      authorization_request.current_build_step = 'wallet_organization'

      authorization_request.validate

      expect(authorization_request.errors.details[:identity_state]).to be_empty
    end

    it 'refuses the submission and points to the step « L’organisation »' do
      authorization_request.valid?(:submit)

      expect(authorization_request.errors.details[:identity_state]).to include(error: :wallet_organization_closed)
      expect(WalletRegistry::SummaryAlerts.new(authorization_request).incomplete_steps).to include('wallet_organization')
    end
  end

  describe '#read_only_summary?' do
    it 'is false while the applicant is still filling the request' do
      expect(build(:authorization_request, :registre_wallet, :draft)).not_to be_read_only_summary
      expect(build(:authorization_request, :registre_wallet, :changes_requested)).not_to be_read_only_summary
    end

    it 'is true once the request is submitted' do
      expect(build(:authorization_request, :registre_wallet, :submitted)).to be_read_only_summary
    end
  end

  describe '#recent_events' do
    let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted) }

    it 'lists the latest event first' do
      older = create(:authorization_request_event, :submit, authorization_request:, created_at: 2.days.ago)
      newer = create(:authorization_request_event, :submit, authorization_request:, created_at: 1.day.ago)

      recent_ids = authorization_request.recent_events.map(&:id)

      expect(recent_ids.index(newer.id)).to be < recent_ids.index(older.id)
    end
  end
end
