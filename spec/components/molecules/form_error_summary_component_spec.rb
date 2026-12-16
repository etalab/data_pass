RSpec.describe Molecules::FormErrorSummaryComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(record: authorization_request)) }

  let(:authorization_request) do
    build(:authorization_request, :registre_wallet, organization: create(:organization, siret: '21920023500014'), **attributes).tap do |request|
      request.current_build_step = 'wallet_organization'
      request.validate
    end
  end
  let(:attributes) { { wallet_not_registered_elsewhere: true } }

  it 'counts the points to fix' do
    expect(rendered).to have_css('.fr-alert--error h3', text: '2 points à corriger avant de continuer')
  end

  it 'leaves no margin under the list, like the prototype' do
    expect(rendered).to have_css('.fr-alert--error ul.fr-mb-0')
  end

  it 'uses the wording of the prototype for the support channel' do
    expect(rendered).to have_link('Assistance aux usagers : indiquez au moins un moyen.', href: '#authorization_request_registre_wallet_wallet_support_url')
  end

  context 'without the declaration checked' do
    let(:attributes) { { wallet_privacy_policy_url: 'https://exemple.fr', wallet_support_email: 'contact@clamart.fr' } }

    it 'uses the wording of the prototype' do
      expect(rendered).to have_link('Cochez cette case pour continuer.')
    end
  end

  it 'links each point to its field' do
    expect(rendered).to have_link('Indiquez l’adresse de votre politique de confidentialité, par exemple https://www.exemple.fr/confidentialite', href: '#authorization_request_registre_wallet_wallet_privacy_policy_url')
  end

  context 'with a single error using a summary wording' do
    let(:attributes) { { wallet_not_registered_elsewhere: true, wallet_privacy_policy_url: 'http://exemple.fr', wallet_support_email: 'contact@clamart.fr' } }

    it 'uses the singular title and the summary wording' do
      expect(rendered).to have_css('h3', text: 'Un point à corriger avant de continuer')
      expect(rendered).to have_link('Politique de confidentialité : l’adresse doit commencer par https://')
    end
  end

  context 'without errors' do
    let(:attributes) { { wallet_not_registered_elsewhere: true, wallet_privacy_policy_url: 'https://exemple.fr', wallet_support_email: 'contact@clamart.fr' } }

    it { expect(rendered.to_html).to be_empty }
  end

  context 'with an error on an intended use' do
    let(:use) { authorization_request.wallet_intended_uses.build(id: 42, name: 'Vérifier la majorité', purpose: 'ok') }

    before do
      authorization_request.errors.clear
      use.validate
      authorization_request.errors.import(use.errors.where(:purpose).first, attribute: :'wallet_intended_uses.purpose')
    end

    it 'names the use in the summary wording and links to its field' do
      expect(rendered).to have_link('Vérifier la majorité : la finalité est trop courte.', href: '#authorization_request_registre_wallet_wallet_intended_uses_attributes_42_purpose')
    end
  end

  context 'with an error on an attestation of an intended use' do
    let(:use) { authorization_request.wallet_intended_uses.build(id: 42, name: 'Vérifier la majorité') }
    let(:attestation) { use.requested_rulebooks.build(id: 7, rulebook: WalletRegistry::Rulebook.find_by!(identifier: 'mdl')) }

    before do
      authorization_request.errors.clear
      use.errors.import(attestation.missing_claims_error, attribute: :'requested_rulebooks.requested_claims')
      authorization_request.errors.import(use.errors.first, attribute: :'wallet_intended_uses.requested_rulebooks.requested_claims')
    end

    it 'names the use and the attestation, and links to the attestation' do
      expect(rendered).to have_link(
        'Vérifier la majorité : cochez au moins une donnée dans « Permis de conduire mobile ».',
        href: '#authorization_request_registre_wallet_wallet_intended_uses_attributes_42_requested_rulebooks_attributes_7_requested_claims'
      )
    end
  end
end
