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

  describe 'identity read from the INSEE data of the organization' do
    context 'with a company (SAS)' do
      it 'is not a public sector body' do
        expect([authorization_request.wallet_public_sector?, authorization_request.applicant_capacity]).to eq([false, :unknown])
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

      it 'asks to update the identity before submitting' do
        authorization_request.valid?(:submit)

        expect(error_messages_for(:identity_state)).to eq(['Les informations de votre organisation sont encore en cours de chargement. Mettez-les à jour à l’étape « L’organisation » avant de soumettre votre demande.'])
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

      it 'refuses the submission, telling to update the address with the INSEE then retry' do
        authorization_request.valid?(:submit)

        expect(error_messages_for(:identity_address)).to eq(['Le répertoire Sirene ne donne pas l’adresse de votre établissement. Mettez-la à jour auprès de l’INSEE, puis relancez la récupération depuis l’étape « L’organisation » avant de soumettre votre demande.'])
      end
    end

    context 'when the establishment is diffusible' do
      let(:siret) { '21920023500014' }

      it 'publishes the address read in Sirene' do
        expect(authorization_request.wallet_publishable_address).to eq('1 place Maurice Gunsbourg, 92140 Clamart')
      end

      it { expect(authorization_request.wallet_identity_retry_reason).to be_nil }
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

  describe 'executive certification' do
    let(:user) { create(:user) }
    let(:organization) { create(:organization, siret: '32816124500027') }
    let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:) }

    before { user.add_to_organization(organization).update!(dirigeant_verified_at:) }

    context 'when the applicant is a certified executive of the company' do
      let(:dirigeant_verified_at) { 1.day.ago }

      it 'applies, and is certified' do
        expect([authorization_request.wallet_executive_check_applies?, authorization_request.wallet_certified_executive?(user)]).to eq([true, true])
      end
    end

    context 'when the applicant is not a certified executive of the company' do
      let(:dirigeant_verified_at) { nil }

      it 'applies, and is not certified' do
        expect([authorization_request.wallet_executive_check_applies?, authorization_request.wallet_certified_executive?(user)]).to eq([true, false])
      end
    end

    context 'with a public organization' do
      let(:organization) { create(:organization, siret: '21920023500014') }
      let(:dirigeant_verified_at) { nil }

      it 'does not apply' do
        expect(authorization_request.wallet_executive_check_applies?).to be false
      end
    end
  end
end
