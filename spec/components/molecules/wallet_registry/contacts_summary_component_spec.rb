RSpec.describe Molecules::WalletRegistry::ContactsSummaryComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request:, wording_scope: 'authorization_request_forms.registre_wallet')) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:applicant) { create(:user, given_name: 'YASMINE marie-ÉLODIE', family_name: 'DEMANDEUSE COMMUNE', email: 'yasmine@clamart.fr') }
  let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:, applicant:, contact_technique_phone_number: '0146629000') }

  it 'opens the contacts with the applicant, given name first, in normal case, accents kept' do
    expect(rendered.css('.contact-card__kind').first.text).to eq('Demandeur')
    expect(rendered).to have_css('.contact-card__full_name', text: 'Yasmine Marie-Élodie Demandeuse Commune')
  end

  describe 'link of the applicant with the organization' do
    def link_for(legal_category)
      organization.insee_payload = organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'categorieJuridiqueUniteLegale' => legal_category } })

      render_inline(described_class.new(authorization_request:, wording_scope: 'authorization_request_forms.registre_wallet')).css("##{ActionView::RecordIdentifier.dom_id(authorization_request, :wallet_applicant)} .contact-card__attribute-value").first.text
    end

    it 'names a public agent of the commune' do
      expect(link_for('7210')).to eq('Agent de la commune, connecté par ProConnect avec le compte de son administration')
    end

    it 'names a certified executive of a private organization' do
      applicant.add_to_organization(organization).update!(dirigeant_verified_at: 1.day.ago)

      expect(link_for('5710')).to eq('Dirigeant de l’organisation, certifié par ProConnect')
    end

    it 'does not claim a certification that ProConnect withdrew' do
      applicant.add_to_organization(organization).update!(dirigeant_verified_at: nil)

      expect(link_for('5710')).to eq('Dirigeant de l’organisation, certification par ProConnect à refaire')
    end

    it 'claims nothing while the public sector of the organization is unknown' do
      expect(link_for(nil)).to eq('À confirmer, une fois les informations de l’organisation récupérées')
    end
  end

  it 'shows the phone numbers of the contacts by pairs of digits' do
    expect(rendered).to have_css('.contact-card__attribute-value', text: '01 46 62 90 00')
  end
end
