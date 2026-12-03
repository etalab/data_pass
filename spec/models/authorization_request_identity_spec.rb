RSpec.describe AuthorizationRequestIdentity do
  subject(:identity) { described_class.new(authorization_request) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { AuthorizationRequest::RegistreWallet.new(form_uid: 'registre-wallet', organization:) }

  describe '#copy_from_organization' do
    it 'copies into the request the identity read from the INSEE data of the organization' do
      identity.copy_from_organization

      expect(authorization_request).to have_attributes(identity_state: 'sirene', identity_legal_name: 'COMMUNE DE CLAMART', identity_retrieved_at: be_present)
    end

    context 'without organization' do
      let(:organization) { nil }

      it { expect { identity.copy_from_organization }.not_to change(authorization_request, :data) }
    end
  end

  describe '#mark_unavailable' do
    it 'marks an identity not retrieved yet as unavailable' do
      authorization_request.identity_state = 'sirene_pending'

      expect { identity.mark_unavailable }.to change(authorization_request, :identity_state).to('sirene_unavailable')
    end

    it 'keeps an identity already retrieved' do
      identity.copy_from_organization

      expect { identity.mark_unavailable }.not_to change(authorization_request, :identity_state)
    end
  end
end
