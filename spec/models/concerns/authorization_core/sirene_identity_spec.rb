RSpec.describe AuthorizationCore::SireneIdentity do
  let(:organization) { create(:organization, siret: '21920023500014').tap { |org| org.update!(insee_payload: nil) } }
  let(:insee_payload) { insee_sirene_api_etablissement_valid_payload(siret: '21920023500014', full: true) }

  def insee_payload_arrives
    Organization.where(id: organization.id).update_all(insee_payload:, last_insee_payload_updated_at: Time.zone.now)
  end

  describe 'saving a draft whose identity is still loading' do
    let!(:draft) { create(:authorization_request, :registre_wallet, organization:) }

    it 'takes the identity arrived meanwhile, even when the draft was loaded before it arrived' do
      draft_loaded_before = AuthorizationRequest.find(draft.id)
      insee_payload_arrives

      draft_loaded_before.update!(wallet_support_email: 'support@clamart.fr')

      expect(draft.reload).to have_attributes(identity_source: 'sirene', identity_legal_name: 'COMMUNE DE CLAMART', wallet_support_email: 'support@clamart.fr')
    end

    it 'keeps waiting while the identity has not arrived, even after an INSEE failure' do
      organization.update!(insee_consecutive_failures: 1)

      draft.update!(wallet_support_email: 'support@clamart.fr')

      expect(draft.reload.identity_source).to eq('sirene_pending')
    end
  end

  describe 'creating a draft from an organization loaded before its identity arrived' do
    it 'saves the arrived identity' do
      draft = build(:authorization_request, :registre_wallet, organization:)
      insee_payload_arrives

      draft.save!

      expect(draft.reload.identity_source).to eq('sirene')
    end
  end

  describe '#copy_loaded_identity!' do
    let!(:draft) { create(:authorization_request, :registre_wallet, organization:) }

    it 'keeps what the applicant saved since the draft was loaded' do
      draft_loaded_by_job = AuthorizationRequest.find(draft.id)
      AuthorizationRequest.find(draft.id).update!(wallet_support_email: 'support@clamart.fr')
      insee_payload_arrives

      draft_loaded_by_job.copy_loaded_identity!

      expect(draft.reload).to have_attributes(identity_source: 'sirene', wallet_support_email: 'support@clamart.fr')
    end
  end
end
