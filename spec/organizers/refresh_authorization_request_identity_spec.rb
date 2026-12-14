RSpec.describe RefreshAuthorizationRequestIdentity do
  subject(:refresh) { described_class.call(authorization_request:) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, organization:) }

  context 'when the INSEE answers' do
    before do
      allow(UpdateOrganizationINSEEPayload).to receive(:call) do
        organization.update!(insee_payload: organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'denominationUniteLegale' => 'NOUVEAU NOM' } }), last_insee_payload_updated_at: Time.zone.now)
      end
    end

    it 'shows the new identity in the draft' do
      expect([refresh.success?, authorization_request.reload.identity_legal_name]).to eq([true, 'NOUVEAU NOM'])
    end
  end

  context 'when the INSEE does not answer' do
    before { allow(UpdateOrganizationINSEEPayload).to receive(:call) }

    it 'fails and keeps the identity already read' do
      expect([refresh.success?, authorization_request.reload.identity_state]).to eq([false, 'sirene'])
    end
  end
end
