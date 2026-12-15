# @label Bouton d’action de l’étape « Les utilisations prévues » du registre wallet
#
# Bouton qui envoie tout le formulaire de l’étape vers son action (ajouter ou supprimer une utilisation, ajouter ou
# retirer une attestation), sans validation du navigateur : la saisie en cours est enregistrée avant l’action, même
# sans JavaScript.
#
# **Où** : registre wallet, étape 3 : « Ajouter une utilisation prévue », le bouton « Ajouter » du catalogue et le
# bouton de confirmation des modales de suppression.
class Atoms::WalletRegistry::StepActionButtonComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::IntendedUsesPreviewData

  # @label 1. Ajouter une utilisation prévue
  def add_use
    render Atoms::WalletRegistry::StepActionButtonComponent.new(
      authorization_request: draft_request, command: 'add_use', label: 'Ajouter une utilisation prévue',
      class: 'fr-btn fr-btn--secondary fr-btn--icon-left fr-icon-add-line'
    )
  end
end
