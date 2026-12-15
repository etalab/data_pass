RSpec.describe Organisms::WalletRegistry::IntendedUseDataComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(form:, focus_key:)) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:form) { DsfrFormBuilder.new('authorization_request_registre_wallet[wallet_intended_uses_attributes][0]', use, vc_test_controller.view_context, {}) }
  let(:focus_key) { nil }
  let(:pid) { WalletRegistry::Rulebook.available.find_by!(identifier: 'pid') }
  let(:add_button_id) { 'authorization_request_registre_wallet_wallet_intended_uses_attributes_0_requested_rulebooks' }

  it 'lists the attestations, the first one opened, and offers the catalog' do
    expect(rendered).to have_css('.att-d', count: 1)
    expect(rendered).to have_field("authorization_request_registre_wallet[wallet_intended_uses_attributes][0][requested_rulebooks_attributes][#{use.active_requested_rulebooks.first.id}][id]", type: :hidden, with: use.active_requested_rulebooks.first.id.to_s)
    expect(rendered).to have_css('button.fr-accordion__btn[aria-expanded="true"]', text: 'Permis de conduire mobile')
    catalog_path = "/formulaires/registre-wallet/demande/#{authorization_request.id}/utilisations-prevues/#{use.id}/attestations"

    expect(rendered).to have_css("a##{add_button_id}[href='#{catalog_path}'][aria-controls='main-modal'][data-turbo-frame='main-modal-content']", text: 'Ajouter une attestation')
  end

  context 'when the applicant comes back from the catalog with a new attestation' do
    let(:focus_key) { "rulebook_#{pid.id}" }

    before { use.add_rulebook(pid) }

    it 'opens and focuses that attestation' do
      expect(rendered).to have_css('button.fr-accordion__btn[aria-expanded="true"][autofocus]', text: 'Données d’identification personnelle (PID)')
      expect(rendered).to have_css('button.fr-accordion__btn[aria-expanded="false"]', text: 'Permis de conduire mobile')
    end
  end

  context 'without any attestation, after « Suivant »' do
    before do
      use.requested_rulebooks.each(&:mark_for_destruction)
      use.validate
    end

    it 'says that no attestation is requested, and links the error to the add button' do
      expect(rendered).to have_text('Aucune attestation')
      expect(rendered).to have_css("##{add_button_id}-messages .fr-message--error")
      expect(rendered).to have_css("a##{add_button_id}[aria-describedby='#{add_button_id}-messages']")
    end
  end

  context 'when the add button has the focus' do
    let(:focus_key) { 'add_rulebook' }

    it 'focuses it' do
      expect(rendered).to have_css("a##{add_button_id}[autofocus]")
    end
  end
end
