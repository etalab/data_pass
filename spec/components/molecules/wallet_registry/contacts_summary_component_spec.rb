RSpec.describe Molecules::WalletRegistry::ContactsSummaryComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request:)) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:applicant) { create(:user, given_name: 'YASMINE marie-ÉLODIE', family_name: 'DEMANDEUSE COMMUNE', email: 'yasmine@clamart.fr') }
  let(:authorization_request) { build(:authorization_request, :registre_wallet, :submitted, organization:, applicant:, identity_public_sector: 'true', identity_legal_category_code: '7210', wallet_technical_contact_phone_number: '0146629000') }

  it 'opens the contacts with the applicant, given name first, in normal case, accents kept' do
    expect(rendered.css('.contact-card__kind').first.text).to eq('Demandeur')
    expect(rendered).to have_css('.contact-card__full_name', text: 'Yasmine Marie-Élodie Demandeuse Commune')
  end

  describe 'link of the applicant with the organization' do
    def link_for(public_sector)
      authorization_request.identity_public_sector = public_sector

      render_inline(described_class.new(authorization_request:)).css("##{ActionView::RecordIdentifier.dom_id(authorization_request, :wallet_applicant)} .contact-card__attribute-value").first.text
    end

    it 'names a public agent of the commune' do
      expect(link_for('true')).to eq('Agent de la commune, connecté par ProConnect avec le compte de son administration')
    end

    it 'names a certified executive of a private organization' do
      expect(link_for('false')).to start_with('Dirigeant de la commune')
    end

    it 'claims nothing while the public sector of the organization is unknown' do
      expect(link_for(nil)).to eq('À confirmer, une fois les informations de la commune récupérées')
    end
  end

  it 'shows the phone numbers of the contacts by pairs of digits' do
    expect(rendered).to have_css('.contact-card__attribute-value', text: '01 46 62 90 00')
  end
end
