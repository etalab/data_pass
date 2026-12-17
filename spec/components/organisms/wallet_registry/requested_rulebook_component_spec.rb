RSpec.describe Organisms::WalletRegistry::RequestedRulebookComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(form:, open:, focused:)) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:requested_rulebook) { use.active_requested_rulebooks.first }
  let(:open) { true }
  let(:focused) { false }
  let(:form) { DsfrFormBuilder.new('authorization_request_registre_wallet[wallet_intended_uses_attributes][0][requested_rulebooks_attributes][0]', requested_rulebook, vc_test_controller.view_context, {}) }
  let(:button_id) { 'authorization_request_registre_wallet_wallet_intended_uses_attributes_0_requested_rulebooks_attributes_0_requested_claims' }
  let(:age_over_18) { requested_rulebook.rulebook.claims.find_by!(identifier: 'age_over_18') }

  it 'counts the checked data in the accordion title, and checks them' do
    expect(rendered).to have_css('button.fr-accordion__btn[aria-expanded="true"]', text: 'Permis de conduire mobile · 1 donnée demandée')
    expect(rendered).to have_checked_field(id: 'authorization_request_registre_wallet_wallet_intended_uses_attributes_0_requested_rulebooks_attributes_0_claim_age_over_18')
    expect(rendered).to have_css("input[type='checkbox'][value='#{age_over_18.id}'][name='authorization_request_registre_wallet[wallet_intended_uses_attributes][0][requested_rulebooks_attributes][0][claim_ids][]']")
  end

  it 'flags a provisional attestation and opens the documentation in a new window' do
    expect(rendered).to have_css('.fr-badge--warning', text: 'Liste provisoire')
    expect(rendered).to have_css('a[target="_blank"] .fr-sr-only', text: 'nouvelle fenêtre')
  end

  it 'asks a confirmation before removing the attestation' do
    expect(rendered).to have_css("button[aria-controls='wallet-remove-rulebook-#{use.id}-#{requested_rulebook.rulebook_id}']", text: 'Retirer cette attestation')
    expect(rendered).to have_css("dialog#wallet-remove-rulebook-#{use.id}-#{requested_rulebook.rulebook_id}")
  end

  context 'when closed and focused' do
    let(:open) { false }
    let(:focused) { true }

    it 'collapses the data and focuses the accordion button' do
      expect(rendered).to have_css('button.fr-accordion__btn[aria-expanded="false"][autofocus]')
      expect(rendered).to have_no_css('.fr-collapse--expanded')
    end
  end

  context 'when just added, hence open and focused' do
    let(:focused) { true }

    it 'opens every group of data and focuses the accordion button' do
      group_count = requested_rulebook.groups.size

      expect(rendered).to have_css('button.fr-accordion__btn[aria-expanded="true"][autofocus]')
      expect(rendered).to have_css('.grp__body.fr-collapse.fr-collapse--expanded', count: group_count)
      expect(rendered).to have_css('.grp__head button[aria-expanded="true"]', count: group_count)
    end
  end

  context 'when open but not just added' do
    it 'keeps the groups of data collapsed, with their summary' do
      expect(rendered).to have_no_css('.grp__body.fr-collapse--expanded')
      expect(rendered).to have_no_css('.grp__head button[aria-expanded="true"]')
    end
  end

  context 'when no data is checked after « Suivant »' do
    before do
      requested_rulebook.claim_ids = []
      requested_rulebook.missing_claims_error
    end

    it 'shows the error and links it to the accordion button' do
      message_id = "#{button_id}-messages"

      expect(rendered).to have_css("##{message_id} .fr-message--error")
      expect(rendered).to have_css("button.fr-accordion__btn[aria-describedby='#{message_id}']")
    end
  end
end
