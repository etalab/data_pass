RSpec.describe RefreshAuthorizationRequestIdentity do
  subject(:refresh) { described_class.call(authorization_request:) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, organization:) }

  context 'when the INSEE answers' do
    before { allow(UpdateOrganizationINSEEPayload).to receive(:call) { organization.update!(last_insee_payload_updated_at: Time.zone.now) } }

    it 'copies the identity again into the request' do
      authorization_request.update!(identity_legal_name: 'ANCIEN NOM')

      expect([refresh.success?, authorization_request.reload.identity_legal_name]).to eq([true, 'COMMUNE DE CLAMART'])
    end
  end

  context 'when the INSEE does not answer' do
    before { allow(UpdateOrganizationINSEEPayload).to receive(:call) }

    it 'fails and keeps an identity already retrieved' do
      expect([refresh.success?, authorization_request.reload.identity_state]).to eq([false, 'sirene'])
    end

    context 'with an identity still loading whose INSEE data arrived meanwhile' do
      before { authorization_request.update!(identity_state: 'sirene_pending', identity_legal_name: nil) }

      it 'copies the INSEE data already there' do
        expect([refresh.success?, authorization_request.reload.identity_state, authorization_request.identity_legal_name]).to eq([true, 'sirene', 'COMMUNE DE CLAMART'])
      end
    end

    context 'with an identity still loading and no INSEE data' do
      before do
        organization.update!(insee_payload: nil)
        authorization_request.update!(identity_state: 'sirene_pending')
      end

      it 'marks it unavailable' do
        expect([refresh.success?, authorization_request.reload.identity_state]).to eq([false, 'sirene_unavailable'])
      end
    end
  end
end
