RSpec.describe ProposeWalletServiceIdentifier do
  subject(:result) { described_class.call(authorization_request:, authorization_request_params: ActionController::Parameters.new(params)) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, wallet_service_name: 'Vélo Été', wallet_service_identifier: 'velo-ete') }

  context 'when the name changes and the identifier was proposed from the former name' do
    let(:params) { { wallet_service_name: 'Vélo Été Lyon', wallet_service_identifier: 'velo-ete' } }

    it 'puts the identifier proposed from the new name in the params, and says so' do
      expect(result.authorization_request_params[:wallet_service_identifier]).to eq('velo-ete-lyon')
      expect(result.wallet_service_identifier_proposed).to be(true)
    end
  end

  context 'when the applicant empties the identifier' do
    let(:params) { { wallet_service_identifier: '' } }

    it 'proposes it again from the name' do
      expect(result.authorization_request_params[:wallet_service_identifier]).to eq('velo-ete')
    end
  end

  context 'when the applicant typed an identifier' do
    let(:params) { { wallet_service_name: 'Vélo Été Lyon', wallet_service_identifier: 'mon-service' } }

    it 'leaves the params as sent' do
      expect(result.authorization_request_params[:wallet_service_identifier]).to eq('mon-service')
      expect(result.wallet_service_identifier_proposed).to be_nil
    end
  end

  context 'with another kind of request' do
    let(:authorization_request) { create(:authorization_request, :api_entreprise) }
    let(:params) { { intitule: 'Nouveau titre' } }

    it 'leaves the params as sent' do
      expect(result.authorization_request_params).to eq(ActionController::Parameters.new(params))
    end
  end
end
