RSpec.describe Molecules::WalletRegistry::IdentityPointComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(point:, verification:, check: point.check || WalletRegistry::IdentityCheck.new(point: point.key))) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, organization:, applicant: create(:user, current_organization: organization)) }
  let(:verification) { WalletRegistry::RequestVerification.new(authorization_request) }
  let(:verifier) { create(:user, :wallet_verifier, given_name: 'Vincent', family_name: 'Mazalaigue') }

  def point_named(key)
    verification.points.find { |identity_point| identity_point.key == key }
  end

  context 'with the legal name' do
    let(:point) { point_named(:legal_name) }

    it 'shows the annex point, its value and its source, to verify' do
      expect(rendered).to have_css('h3', text: 'Nom officiel')
      expect(rendered).to have_text('Annexe I, point 1')
      expect(rendered).to have_text('COMMUNE DE CLAMART')
      expect(rendered).to have_css('.fr-badge', exact_text: 'Sirene')
      expect(rendered).to have_css('.fr-badge--info', exact_text: 'À vérifier')
    end

    it 'keeps a grey badge for a reliable source' do
      expect(rendered).to have_no_css('.fr-badge--yellow-tournesol')
    end

    it 'opens the organization page of the Annuaire des entreprises in a new tab' do
      link = rendered.at_css('a[href="https://annuaire-entreprises.data.gouv.fr/entreprise/219200235"]')

      expect(link['target']).to eq('_blank')
      expect(link['rel']).to include('noopener')
      expect(link.text).to include('nouvelle fenêtre')
    end

    it 'helps the verifier compare the name' do
      expect(rendered).to have_text('Comparez le nom officiel avec la dénomination de l’organisation sur l’Annuaire des entreprises.')
    end

    it 'asks whether the point is conforming, with the consequence of each choice' do
      expect(rendered).to have_css('fieldset legend', text: 'Ce point est-il conforme ?')
      expect(rendered).to have_css('.fr-radio-rich label', text: 'Conforme')
      expect(rendered).to have_css('.fr-radio-rich label .fr-hint-text', text: 'Le point compte pour l’inscription.')
      expect(rendered).to have_css('.fr-radio-rich label', text: 'Non conforme')
      expect(rendered).to have_css('.fr-radio-rich label .fr-hint-text', text: 'Vous devrez rejeter la demande.')
      expect(rendered).to have_no_css('input[type="radio"][checked]')
    end
  end

  context 'with a service name backed by a proof' do
    let(:point) { point_named(:service_name) }

    it 'flags the declared value with a yellow badge and shows the proof' do
      expect(rendered).to have_css('.fr-badge.fr-badge--yellow-tournesol', exact_text: 'Déclaré, avec justificatif')
      expect(rendered).to have_link('dummy.pdf')
    end

    it 'says what the proof must show' do
      expect(rendered).to have_text('Ouvrez la pièce : elle doit venir de l’organisation ou d’une source officielle, nommer COMMUNE DE CLAMART et porter le nom « Vélocité Libre-service ».')
    end
  end

  context 'without a declared website' do
    let(:point) { point_named(:website) }

    it 'says there is nothing to verify' do
      expect(rendered).to have_text('Aucun site déclaré : rien à vérifier, classez ce point conforme.')
    end
  end

  context 'with a website saved without validation while a correction is requested' do
    let(:point) { point_named(:website) }

    before { authorization_request.update_columns(state: 'changes_requested', data: authorization_request.data.merge('wallet_website_url' => website_url)) }

    context 'when it is not an https URL' do
      let(:website_url) { 'javascript:alert(document.domain)' }

      it 'shows the value without making it a link' do
        expect(rendered).to have_text('javascript:alert(document.domain)')
        expect(rendered).to have_no_link('Ouvrir le site déclaré')
        expect(rendered).to have_no_css('a[href^="javascript"]')
      end
    end

    context 'when it is an https URL' do
      let(:website_url) { 'https://www.clamart.fr' }

      it { expect(rendered).to have_link('Ouvrir le site déclaré', href: 'https://www.clamart.fr') }
    end
  end

  context 'when the establishment is not diffusible' do
    let(:organization) { create(:organization, siret: '12345678900023') }
    let(:point) { point_named(:address) }

    it 'flags the partial diffusion access' do
      expect(rendered).to have_css('.fr-badge', exact_text: 'Sirene, diffusion partielle')
      expect(rendered).to have_text('L’Annuaire ne montre pas cette adresse')
    end
  end

  context 'when the verifier classified the point non conforming' do
    let(:point) { point_named(:website) }

    before do
      travel_to Time.zone.local(2026, 12, 8, 14, 30)
      create(:wallet_identity_check, authorization_request:, user: verifier, point: 'website', result: 'non_conforming', reason: 'Le site imite celui de la mairie.')
    end

    it 'shows the choice, its author, its time and its reason' do
      expect(rendered).to have_css('.fr-badge--error', exact_text: 'Non conforme')
      expect(rendered).to have_text('Résultat fixé par')
      expect(rendered).to have_text('Règle 1 : Vérification humaine : non conforme')
      expect(rendered).to have_text('MAZALAIGUE Vincent, le 08/12/2026 à 14:30')
      expect(rendered).to have_text('Contrôle enregistré à 14:30')
      expect(rendered).to have_css('input[type="radio"][value="non_conforming"][checked]')
      expect(rendered).to have_field('Motif', with: 'Le site imite celui de la mairie.')
    end
  end

  context 'with a choice rejected for lack of reason' do
    subject(:rendered) { render_inline(described_class.new(point:, verification:, check:)) }

    let(:point) { point_named(:website) }
    let(:check) { WalletRegistry::IdentityCheck.new(authorization_request:, user: verifier, point: 'website', result: 'non_conforming', fingerprint: point.fingerprint).tap(&:validate) }

    it 'flags the reason field and links the error to it' do
      textarea = rendered.at_css('textarea')
      error = rendered.at_css('.fr-input-group--error .fr-message--error')

      expect(error.text).to eq('Indiquez le motif de non-conformité. Il vous servira à motiver le rejet.')
      expect(textarea['aria-describedby']).to include(error.parent['id'])
      expect(rendered).to have_css('input[type="radio"][value="non_conforming"][checked]')
    end
  end

  context 'when a decision was made' do
    let(:point) { point_named(:legal_name) }

    before { authorization_request.update!(state: 'validated') }

    it 'offers no choice anymore' do
      expect(rendered).to have_no_css('form')
      expect(rendered).to have_no_field(type: 'radio')
    end
  end

  context 'with a choice submitted without a result' do
    subject(:rendered) { render_inline(described_class.new(point:, verification:, check:)) }

    let(:point) { point_named(:website) }
    let(:check) { WalletRegistry::IdentityCheck.new(authorization_request:, user: verifier, point: 'website', result: nil).tap(&:validate) }

    it 'flags the fieldset and links its error to it' do
      fieldset = rendered.at_css('fieldset.fr-fieldset--error')
      error = fieldset.at_css('.fr-messages-group .fr-message--error')

      expect(error.text).to eq('Indiquez si le point est conforme ou non conforme.')
      expect(fieldset['aria-labelledby'].split).to include(error.parent['id'])
    end
  end
end
