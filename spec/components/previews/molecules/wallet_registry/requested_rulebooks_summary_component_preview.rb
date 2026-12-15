# @label Résumé des données d’une utilisation (étape « Les utilisations prévues » du registre wallet)
#
# Les données cochées, par attestation, affichées dans l’en-tête d’une carte repliée. L’enregistrement automatique le
# renvoie après chaque changement.
#
# **Où** : registre wallet, étape 3, en-tête d’une utilisation repliée.
class Molecules::WalletRegistry::RequestedRulebooksSummaryComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::IntendedUsesPreviewData

  # @label 1. Une attestation sans donnée cochée
  def rulebook_without_claim
    render_summary(account_use(claims: []))
  end

  # @label 2. Deux attestations cochées
  def two_rulebooks
    use = account_use
    add_rulebook(use, 'mdl', claims: %w[age_over_18], id: 3)

    render_summary(use)
  end

  private

  def render_summary(use)
    render Molecules::WalletRegistry::RequestedRulebooksSummaryComponent.new(use:)
  end
end
