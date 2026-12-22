RSpec.describe Molecules::WalletRegistry::OrganizationSummaryComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request:)) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:, wallet_privacy_policy_url: 'https://www.clamart.fr/confidentialite', wallet_support_email: 'contact@clamart.fr', wallet_support_phone: '0146629000', wallet_not_registered_elsewhere: true) }

  it 'groups the identification and the information for users' do
    expect(rendered).to have_css('h3', text: 'Identification')
    expect(rendered).to have_css('h3', text: 'Informations pour les usagers')
  end

  it 'reads each information as a small grey label followed by its value' do
    expect(rendered).to have_css('.contact-card__attribute-label', text: 'Nom officiel')
    expect(rendered).to have_css('.contact-card__attribute-value', text: 'COMMUNE DE CLAMART')
    expect(rendered).to have_css('.contact-card__attribute-value', text: '219 200 235 00014')
    expect(rendered.css('.contact-card__attribute-label').map { |label| label.text.strip }.each_cons(2)).to include(['Numéro SIREN', 'Numéro de SIRET'])
    expect(rendered).to have_css('.contact-card__attribute-value', exact_text: '219 200 235')
    expect(rendered).to have_css('.contact-card__attribute-value', text: 'Oui, d’après la catégorie juridique (Commune)')
    expect(rendered).to have_css('.contact-card__attribute-value', text: '1 place Maurice Gunsbourg, 92140 Clamart')
    expect(rendered).to have_css('.contact-card__attribute-value', text: 'Déclarée')
  end

  it 'lays out the information for users on two columns' do
    expect(rendered).to have_css('.fr-col-md-6 .contact-card__attribute-label', text: 'Politique de confidentialité par défaut')
    expect(rendered).to have_css('.fr-col-md-6 .contact-card__attribute-value', text: 'contact@clamart.fr')
  end

  it 'shows the support phone by pairs of digits' do
    expect(rendered).to have_css('.contact-card__attribute-value', text: '01 46 62 90 00')
  end

  it 'does not repeat the panel of the step: no icon, no badge' do
    expect(rendered).to have_no_css('.fr-badge')
    expect(rendered).to have_no_css('.wx-org__icon')
  end

  context 'with a non diffusible establishment (fixture : forme supposée de la réponse 3.11 privée, non vérifiée sur un vrai SIRET)' do
    let(:organization) { create(:organization, siret: '12345678900023') }

    it 'shows the address read in Sirene, saying it is not published' do
      expect(rendered).to have_css('.contact-card__attribute-value', text: /12 rue des Cyclistes, 69003 Lyon 3e Arrondissement\s*Non publiée : votre établissement n’est pas diffusible\./)
    end

    context 'when read by a verifier' do
      subject(:rendered) { render_inline(described_class.new(authorization_request:, audience: :verifier)) }

      it 'does not address the reader as the owner of the establishment' do
        expect(rendered).to have_text('Non publiée : l’établissement n’est pas diffusible.')
        expect(rendered).to have_no_text('votre établissement')
      end
    end
  end

  describe 'public sector line' do
    def public_sector_value
      rendered
      page.find(:xpath, "//dt[normalize-space() = 'Organisme du secteur public']/following-sibling::dd").text.strip
    end

    it 'says yes for a municipality, with the reason' do
      expect(public_sector_value).to eq('Oui, d’après la catégorie juridique (Commune)')
    end

    context 'with a company' do
      let(:organization) { create(:organization, siret: '32816124500027') }

      it 'says no, with the reason' do
        expect(public_sector_value).to start_with('Non, d’après la catégorie juridique')
      end
    end

    context 'when the classification is not known' do
      let(:authorization_request) { build(:authorization_request, :registre_wallet, organization: organization.tap { |org| org.insee_payload = org.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'categorieJuridiqueUniteLegale' => nil } }) }) }

      it 'says it is not filled, without any reason' do
        expect(public_sector_value).to eq('Non renseigné')
      end
    end

    context 'when the identity is still loading' do
      let(:authorization_request) do
        build(:authorization_request, :registre_wallet, organization: organization.tap { |org| org.insee_payload = nil })
      end

      it 'says it is loading' do
        expect(public_sector_value).to eq('En cours de chargement')
      end
    end
  end

  context 'when the identity is still loading' do
    let(:authorization_request) { build(:authorization_request, :registre_wallet, organization: organization.tap { |org| org.insee_payload = nil }) }

    it 'says the name and the address are loading, instead of the SIRET' do
      expect(rendered).to have_css('.contact-card__attribute-value', text: 'En cours de chargement', count: 3)
      expect(rendered).to have_no_text('nom inconnu')
    end
  end

  context 'when Sirene did not answer' do
    let(:authorization_request) { build(:authorization_request, :registre_wallet, organization: organization.tap { |org| org.assign_attributes(insee_payload: nil, insee_consecutive_failures: 1) }) }

    it 'says the name and the address are not filled, without the public sector line' do
      expect(rendered).to have_css('.contact-card__attribute', text: /Nom officiel\s*Non renseigné/)
      expect(rendered).to have_css('.contact-card__attribute', text: /Adresse d’établissement\s*Non renseigné/)
      expect(rendered).to have_no_css('.contact-card__attribute-label', text: 'Organisme du secteur public')
      expect(rendered).to have_no_text('nom inconnu')
    end
  end

  describe 'support phone' do
    {
      '0146629000' => '01 46 62 90 00',
      '01.46.62.90.00' => '01 46 62 90 00',
      '+33 1 46 62 90 02' => '01 46 62 90 02',
      '+33 (0)4 72 00 00 01' => '+33 (0)4 72 00 00 01',
      '+590 690 12 34 56' => '+590 6 90 12 34 56',
      '+687 12 34 56' => '+687 12 34 56',
      '12 ab' => '12 ab',
    }.each do |entered, displayed|
      it "shows « #{entered} » as « #{displayed} »" do
        authorization_request.wallet_support_phone = entered

        expect(rendered).to have_text(displayed)
      end
    end
  end
end
