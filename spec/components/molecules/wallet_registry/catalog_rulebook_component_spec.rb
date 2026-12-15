RSpec.describe Molecules::WalletRegistry::CatalogRulebookComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request:, use:, rulebook:, embedded:)) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:rulebook) { WalletRegistry::Rulebook.available.find_by!(identifier: 'pid') }
  let(:embedded) { true }
  let(:rulebooks_path) { "/formulaires/registre-wallet/demande/#{authorization_request.id}/utilisations-prevues/#{use.id}/attestations" }

  it 'describes the attestation and links to its documentation in a new window' do
    expect(rendered).to have_css('h2', text: 'Données d’identification personnelle (PID)')
    expect(rendered).to have_css('a[target="_blank"][rel="noopener"] .fr-sr-only', text: 'nouvelle fenêtre')
  end

  it 'posts the form of the step to the attestations of the use, from the window, out of the frame' do
    expect(rendered).to have_css("button[type='submit'][form='#{ActionView::RecordIdentifier.dom_id(authorization_request)}'][formaction='#{rulebooks_path}?rulebook_id=#{rulebook.id}'][name='_method'][value='post'][data-turbo-frame='_top']")
    expect(rendered).to have_no_css('form')
  end

  context 'when shown on the full page, without JavaScript' do
    let(:embedded) { false }

    it 'posts its own form to the attestations of the use' do
      expect(rendered).to have_css("form[action='#{rulebooks_path}'][method='post'] input[name='rulebook_id'][value='#{rulebook.id}']", visible: :hidden)
      expect(rendered).to have_css('form button', text: 'Ajouter')
    end
  end

  context 'when the use already has the attestation' do
    let(:rulebook) { use.active_requested_rulebooks.first.rulebook }

    it 'disables the button' do
      expect(rendered).to have_button(disabled: true, text: 'Déjà ajoutée')
    end
  end
end
