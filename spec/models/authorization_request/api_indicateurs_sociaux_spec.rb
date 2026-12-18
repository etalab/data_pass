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

  describe 'scopes' do
    it 'offers each of the 3 indicators with and without confidentiality filter' do
      expect(authorization_request.available_scopes.map(&:value)).to eq(%w[
        pyramide_ages_filtre
        pyramide_ages_sans_filtre
        turnover_filtre
        turnover_sans_filtre
        remuneration_filtre
        remuneration_sans_filtre
      ])
    end

    it 'groups the two choices under their indicator' do
      expect(authorization_request.available_scopes.map(&:group).uniq).to eq(['Pyramide des âges', 'Turnover', 'Rémunération'])
    end
  end

  describe 'justification for indicators without confidentiality filter' do
    it 'is required as soon as one indicator is chosen without filter' do
      authorization_request.scopes = %w[pyramide_ages_filtre turnover_sans_filtre]
      authorization_request.indicateurs_sans_filtre_justification = nil

      expect(authorization_request).not_to be_valid(:submit)
      expect(authorization_request.errors[:indicateurs_sans_filtre_justification]).to be_present
    end

    it 'is accepted once filled' do
      authorization_request.scopes = %w[turnover_sans_filtre]
      authorization_request.indicateurs_sans_filtre_justification = 'Les petits effectifs comptent pour notre mission.'

      expect(authorization_request).to be_valid(:submit)
    end

    it 'is not required when every indicator keeps its filter' do
      authorization_request.scopes = %w[pyramide_ages_filtre turnover_filtre remuneration_filtre]
      authorization_request.indicateurs_sans_filtre_justification = nil

      expect(authorization_request).to be_valid(:submit)
    end
  end

  describe 'summary' do
    it 'lists its blocks in the same order as the form steps' do
      expect(authorization_request.definition.blocks.pluck(:name)).to eq(authorization_request.form.steps.pluck(:name))
    end

    it 'asks to accept the terms of service and to confirm the power to commit the organization, not that the DPO is informed' do
      expect(authorization_request.required_consents).to eq(%i[terms_of_service_accepted authority_to_bind_organization_confirmed])
    end

    it 'refuses the submission without the confirmation of the power to commit the organization' do
      authorization_request.authority_to_bind_organization_confirmed = false

      expect(authorization_request).not_to be_valid(:submit)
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
