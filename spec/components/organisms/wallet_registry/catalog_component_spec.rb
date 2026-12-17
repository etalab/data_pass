RSpec.describe Organisms::WalletRegistry::CatalogComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request:, use:, rulebooks:, query: '', embedded:)) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:rulebooks) { WalletRegistry::Rulebook.for_catalog.to_a }
  let(:embedded) { true }

  it 'names the window after its title, for the use, at the large size' do
    expect(rendered).to have_css("[data-modal-size='large'] h1#fr-modal-title-main-modal", text: 'Ajouter une attestation')
    expect(rendered).to have_text('Vérifier la majorité')
  end

  it 'searches as the applicant types, in the results frame, and announces the count out of it' do
    expect(rendered).to have_css("[data-controller='wallet-catalog'] form[data-turbo-frame='wallet-catalog-results'] input[name='q']")
    expect(rendered).to have_css("p[aria-live='polite']", text: '2 attestations dans le catalogue de la Commission')
    expect(rendered).to have_css('turbo-frame#wallet-catalog-results li .fr-card', count: 2)
    expect(rendered).to have_no_link('Revenir à l’utilisation prévue')
  end

  it 'tells where to ask for a missing attestation, in an accordion closed at first' do
    support_email = authorization_request.definition.support_email

    expect(rendered).to have_css("section.fr-accordion h2.fr-accordion__title button.fr-accordion__btn[aria-expanded='false'][aria-controls='wallet-catalog-missing']", text: 'Mon attestation n’est pas dans la liste')
    expect(rendered).to have_css('div.fr-collapse#wallet-catalog-missing:not(.fr-collapse--expanded)', visible: :all)
    expect(rendered).to have_link(support_email, href: "mailto:#{support_email}", visible: :all)
  end

  context 'when shown on the full page' do
    let(:embedded) { false }

    it 'searches by a plain form, and leads back to the use' do
      expect(rendered).to have_no_css('[data-controller]')
      expect(rendered).to have_no_css('form[data-turbo-frame]')
      expect(rendered).to have_link('Revenir à l’utilisation prévue')
    end
  end
end
