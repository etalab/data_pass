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

  describe 'contacts' do
    it 'asks for the GDPR contacts then the business contact, without technical contact' do
      expect(authorization_request.contact_types).to eq(%i[responsable_traitement delegue_protection_donnees contact_metier])
    end

    it 'requires the business contact email' do
      authorization_request.contact_metier_email = nil

      expect(authorization_request).not_to be_valid(:submit)
      expect(authorization_request.errors[:contact_metier_email]).to be_present
    end
  end
end
