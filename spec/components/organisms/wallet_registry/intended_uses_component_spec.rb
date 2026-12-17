RSpec.describe Organisms::WalletRegistry::IntendedUsesComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request:, form:, opened_use_id:, focus: focused_field)) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:form) { DsfrFormBuilder.new(:authorization_request_registre_wallet, authorization_request, vc_test_controller.view_context, {}) }
  let(:first_use) { authorization_request.wallet_intended_uses.first }
  let!(:last_use) { WalletRegistry::IntendedUse.new(authorization_request:, name: 'Ouvrir un compte client').tap { |use| use.save!(validate: false) } }
  let(:opened_use_id) { nil }
  let(:focused_field) { nil }

  before { authorization_request.wallet_intended_uses.reset }

  it 'counts the certificates, draws one card per use, the last one opened, and previews it' do
    expect(rendered).to have_text('Vous recevrez 2 certificats d’enregistrement, un par utilisation prévue, et un certificat d’accès pour le service.')
    expect(rendered).to have_no_text('ANTS')
    expect(rendered).to have_css(".usage-card#usage-#{first_use.id} fieldset.fr-collapse:not(.fr-collapse--expanded)")
    expect(rendered).to have_css(".usage-card#usage-#{last_use.id} fieldset.fr-collapse--expanded")
    expect(rendered).to have_css('#wallet-preview-use option[selected]', text: 'Ouvrir un compte client')
  end

  it 'offers to add a use' do
    expect(rendered).to have_css("button#wallet-add-intended-use[formaction='/formulaires/registre-wallet/demande/#{authorization_request.id}/utilisations-prevues'][value='post']:not([autofocus])", text: 'Ajouter une utilisation prévue')
  end

  context 'when the applicant comes back to a use, on one of its fields' do
    let(:opened_use_id) { first_use.id.to_s }
    let(:focused_field) { 'name' }

    it 'opens that use only, focuses the field and previews the use' do
      expect(rendered).to have_css(".usage-card#usage-#{first_use.id} fieldset.fr-collapse--expanded input[name$='[name]'][autofocus]")
      expect(rendered).to have_css(".usage-card#usage-#{last_use.id} fieldset.fr-collapse:not(.fr-collapse--expanded)")
      expect(rendered).to have_css('#wallet-preview-use option[selected]', text: 'Vérifier la majorité')
    end
  end

  context 'when the applicant has just deleted a use' do
    let(:focused_field) { 'add_use' }

    it 'focuses the add button' do
      expect(rendered).to have_css('button#wallet-add-intended-use[autofocus]')
    end
  end

  context 'without any use' do
    let!(:last_use) { nil }

    before { first_use.destroy! }

    it 'says that there is no use yet' do
      expect(rendered).to have_css('#wallet-intended-uses-empty', text: 'Aucune utilisation prévue pour l’instant')
    end
  end
end
