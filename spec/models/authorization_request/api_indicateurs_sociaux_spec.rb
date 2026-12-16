RSpec.describe AuthorizationRequest::APIIndicateursSociaux do
  subject(:authorization_request) { build(:authorization_request, :api_indicateurs_sociaux, fill_all_attributes: true) }

  describe 'project' do
    it 'does not ask for a project mockup' do
      expect(authorization_request).not_to respond_to(:maquette_projet)
    end

    it 'still asks for an approximate volume' do
      expect(authorization_request).to respond_to(:volumetrie_approximative)
    end
  end
end
