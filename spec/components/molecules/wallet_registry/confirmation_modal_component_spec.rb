RSpec.describe Molecules::WalletRegistry::ConfirmationModalComponent, type: :component do
  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:requested_rulebook) { use.active_requested_rulebooks.first }

  describe '.delete_use' do
    subject(:rendered) { render_inline(described_class.delete_use(use:)) }

    it 'asks to confirm with an alert dialog named after the use' do
      expect(rendered).to have_css("dialog#wallet-delete-use-#{use.id}[role='alertdialog'][aria-labelledby='wallet-delete-use-#{use.id}-title']")
      expect(rendered).to have_css("h1#wallet-delete-use-#{use.id}-title", text: 'Supprimer l’utilisation prévue « Vérifier la majorité » ?')
    end

    it 'counts the attestations and the data, and says the purpose and the privacy policy go with them' do
      expect(rendered).to have_css("p#wallet-delete-use-#{use.id}-detail", exact_text: '1 attestation, 1 donnée demandée. Sa finalité et sa politique de confidentialité seront aussi retirées de la demande.')
    end

    it 'deletes the use with the form of the step, and lets the applicant cancel' do
      expect(rendered).to have_css("button[type='submit'][formaction='/formulaires/registre-wallet/demande/#{authorization_request.id}/utilisations-prevues/#{use.id}'][name='_method'][value='delete'][formnovalidate]", text: 'Supprimer l’utilisation')
      expect(rendered).to have_css("button[type='button'][aria-controls='wallet-delete-use-#{use.id}']", text: 'Annuler')
    end
  end

  describe '.remove_rulebook' do
    subject(:rendered) { render_inline(described_class.remove_rulebook(use:, requested_rulebook:, claim_count: 1)) }

    it 'names the attestation and the use, and counts the data that will be removed' do
      expect(rendered).to have_css('h1', text: 'Retirer l’attestation « Permis de conduire mobile » ?')
      expect(rendered).to have_text('La donnée cochée dans cette attestation sera aussi retirée de l’utilisation « Vérifier la majorité ».')
      expect(rendered).to have_css("button[formaction='/formulaires/registre-wallet/demande/#{authorization_request.id}/utilisations-prevues/#{use.id}/attestations/#{requested_rulebook.rulebook_id}'][value='delete']")
    end
  end
end
