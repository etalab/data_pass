# @label Attestation demandée (étape « Les utilisations prévues » du registre wallet)
#
# Accordéon d’une attestation du catalogue dans une utilisation prévue : nombre de données cochées, badges, détails
# techniques repliables, données par groupe avec leurs mentions (« peut être absente », « seulement en SD-JWT »…),
# puis « Retirer l’attestation », qui ouvre une confirmation.
#
# **Où** : registre wallet, étape 3, dans la section « Données demandées » de chaque utilisation.
class Organisms::WalletRegistry::RequestedRulebookComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::IntendedUsesPreviewData

  # @label 1. Ouverte, une donnée cochée, attestation provisoire (permis de conduire)
  def open_provisional
    render_rulebook(majority_use, open: true)
  end

  # @label 2. Fermée
  def closed
    render_rulebook(majority_use, open: false)
  end

  # @label 3. Plusieurs données cochées, mentions par format (PID)
  def pid_with_mentions
    render_rulebook(account_use, open: true)
  end

  # @label 4. Aucune donnée cochée
  def no_claim
    render_rulebook(account_use(claims: []), open: true)
  end

  # @label 5. Erreur « au moins une donnée » après « Suivant »
  def no_claim_error
    use = account_use(claims: [])
    use.validate

    render_rulebook(use, open: true)
  end

  private

  def render_rulebook(use, open:)
    requested_rulebook = use.active_requested_rulebooks.first

    render Organisms::WalletRegistry::RequestedRulebookComponent.new(form: rulebook_form(requested_rulebook), open:)
  end
end
