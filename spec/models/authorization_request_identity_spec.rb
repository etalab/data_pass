RSpec.describe AuthorizationRequestIdentity do
  subject(:identity) { described_class.new(authorization_request) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { AuthorizationRequest::RegistreWallet.new(form_uid: 'registre-wallet', organization:) }

  describe '#read_from_organization' do
    it 'reads the identity from the INSEE data of the organization, with the date they were read' do
      expect(identity.read_from_organization).to include('identity_state' => 'sirene', 'identity_legal_name' => 'COMMUNE DE CLAMART', 'identity_retrieved_at' => organization.last_insee_payload_updated_at.iso8601)
    end

    context 'without INSEE data yet' do
      before { organization.update!(insee_payload: nil) }

      it 'gives no reading date' do
        expect(identity.read_from_organization.values_at('identity_state', 'identity_retrieved_at')).to eq(['sirene_pending', nil])
      end
    end
  end

  describe '#copy_from_organization' do
    it 'copies the identity into the data of the request' do
      identity.copy_from_organization

      expect(authorization_request.data).to include('identity_state' => 'sirene', 'identity_legal_name' => 'COMMUNE DE CLAMART')
    end

    context 'without organization' do
      let(:organization) { nil }

      it { expect { identity.copy_from_organization }.not_to change(authorization_request, :data) }
    end
  end
end
