RSpec.describe WebhookAuthorizationRequestSerializer, type: :serializer do
  describe '#serializable_hash' do
    subject(:serializable_hash) { serializer.serializable_hash }

    let(:serializer) { described_class.new(authorization_request) }
    let(:authorization_request) { create(:authorization_request, :api_entreprise_mgdis, :validated) }

    it 'includes the authorization request attributes' do
      expect(serializable_hash).to include(
        :data,
        :organization,
        :applicant,
        :service_provider,
        :authorizations,
        id: authorization_request.id,
        public_id: authorization_request.public_id,
        type: authorization_request.type,
        state: authorization_request.state,
        form_uid: authorization_request.form_uid,
        created_at: authorization_request.created_at,
        last_submitted_at: authorization_request.last_submitted_at,
        last_validated_at: authorization_request.last_validated_at,
      )
    end

    it 'exposes the api metadata only, next to data' do
      authorization_request.update!(metadata: { 'api' => { 'campagne' => 'migration-editeur-x' }, 'datapass' => { 'note' => 'interne' } })

      expect(serializable_hash[:metadata]).to eq('campagne' => 'migration-editeur-x')
      expect(serializable_hash[:data]).not_to have_key(:metadata)
    end

    it 'includes the authorizations' do
      expect(serializable_hash).to have_key(:authorizations)
      expect(serializable_hash[:authorizations]).to be_an(Array)

      authorization_request.reload.authorizations.each do |authorization|
        authorization_hash = serializable_hash[:authorizations].find { |a| a[:id] == authorization.id }
        expect(authorization_hash).to include(
          id: authorization.id,
        )
      end
    end
  end

  describe 'identity of a draft read from the organization' do
    let(:organization) { create(:organization, siret: '21920023500014') }
    let(:authorization_request) { create(:authorization_request, :registre_wallet, organization:) }

    before do
      organization.update!(insee_payload: organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'denominationUniteLegale' => 'NOUVEAU NOM' } }))
      authorization_request.reload
    end

    it 'gives the identity read now' do
      expect(described_class.new(authorization_request).serializable_hash[:data]).to include(identity_legal_name: 'NOUVEAU NOM')
    end
  end
end
