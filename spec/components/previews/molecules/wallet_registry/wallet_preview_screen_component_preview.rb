# @label Écran d’aperçu d’une utilisation (étape « Les utilisations prévues » du registre wallet)
#
# Ce que l’usager verra dans son wallet pour une utilisation : le service, les données cochées par attestation, la
# finalité et la politique de confidentialité. L’enregistrement automatique le renvoie après chaque changement.
#
# **Où** : registre wallet, étape 3, dans l’aperçu de la colonne de droite.
class Molecules::WalletRegistry::WalletPreviewScreenComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::IntendedUsesPreviewData

  # @label 1. Une utilisation sans finalité ni donnée
  def unwritten_use
    render_screen(blank_use)
  end

  # @label 2. Une utilisation remplie
  def filled_use
    render_screen(majority_use)
  end

  private

  def render_screen(use)
    render Molecules::WalletRegistry::WalletPreviewScreenComponent.new(authorization_request: use.authorization_request, use:)
  end
end
