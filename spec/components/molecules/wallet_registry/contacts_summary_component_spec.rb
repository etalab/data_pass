RSpec.describe Molecules::WalletRegistry::ContactsSummaryComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request:, wording_scope: 'authorization_request_forms.registre_wallet')) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:applicant) { create(:user, given_name: 'YASMINE marie-ÉLODIE', family_name: 'DEMANDEUSE COMMUNE', email: 'yasmine@clamart.fr') }
  let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:, applicant:, identity_public_sector: 'true', identity_legal_category_code: '7210', wallet_technical_contact_phone_number: '0146629000') }

  it 'opens the contacts with the applicant, given name first, in normal case, accents kept' do
    expect(rendered.css('.contact-card__kind').first.text).to eq('Demandeur')
    expect(rendered).to have_css('.contact-card__full_name', text: 'Yasmine Marie-Élodie Demandeuse Commune')
  end

  it 'tells the link of the applicant with the organization' do
    expect(rendered).to have_css('.contact-card__attribute-value', text: 'Agent de la commune, connecté par ProConnect')
  end

  it 'shows the phone numbers of the contacts by pairs of digits' do
    expect(rendered).to have_css('.contact-card__attribute-value', text: '01 46 62 90 00')
  end
end
