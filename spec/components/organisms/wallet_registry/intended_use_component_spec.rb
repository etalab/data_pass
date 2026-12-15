RSpec.describe Organisms::WalletRegistry::IntendedUseComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(form:, open:, focus: focused_field)) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:form) { DsfrFormBuilder.new('authorization_request_registre_wallet[wallet_intended_uses_attributes][0]', use, vc_test_controller.view_context, {}) }
  let(:field_prefix) { 'authorization_request_registre_wallet_wallet_intended_uses_attributes_0' }
  let(:open) { true }
  let(:focused_field) { nil }

  it 'draws the use like the other panels of the request, titled by its name' do
    expect(rendered).to have_css("div.#{Molecules::WalletRegistry::PanelComponent::CLASSES.split.join('.')}.usage-card#usage-#{use.id} fieldset.fr-collapse--expanded")
    expect(rendered).to have_css("h3#usage-#{use.id}-title", text: 'Vérifier la majorité')
    expect(rendered).to have_css("fieldset##{field_prefix}_body[aria-labelledby='usage-#{use.id}-title']")
  end

  it 'names its fields after the use, and counts the characters of the purpose' do
    expect(rendered).to have_field('authorization_request_registre_wallet[wallet_intended_uses_attributes][0][name]', with: 'Vérifier la majorité')
    expect(rendered).to have_css("##{field_prefix}_purpose_counter", text: "#{use.purpose.length}/300 caractères")
    expect(rendered).to have_css("input##{field_prefix}_end_date[data-field-format-after='#{field_prefix}_start_date']")
  end

  it 'asks a confirmation before deleting the use' do
    expect(rendered).to have_css("dialog#wallet-delete-use-#{use.id}")
  end

  context 'when closed, after adding the use' do
    let(:open) { false }
    let(:focused_field) { 'name' }

    it 'says so to the script, and focuses the name' do
      expect(rendered).to have_css("#usage-#{use.id} fieldset.fr-collapse:not(.fr-collapse--expanded)")
      expect(rendered).to have_css("input##{field_prefix}_name[autofocus]")
    end
  end
end
