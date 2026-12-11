# @label Catalogue des attestations (étape « Les utilisations prévues » du registre wallet)
#
# Contenu de la fenêtre du catalogue de la Commission : recherche sans accents, résultats dans un turbo-frame,
# compteur annoncé hors de ce frame, et encart « Mon attestation n’est pas dans la liste ». Le même contenu sert de
# page entière sans JavaScript, avec un lien de retour à l’utilisation.
#
# **Où** : registre wallet, étape 3, ouvert par « Ajouter une attestation » dans la `main-modal`.
class Organisms::WalletRegistry::CatalogComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::IntendedUsesPreviewData

  # @label 1. Dans la fenêtre
  def in_window
    render_catalog(majority_use, embedded: true)
  end

  # @label 2. En page entière, pour une utilisation pas encore nommée
  def full_page
    render_catalog(blank_use, embedded: false)
  end

  private

  def render_catalog(use, embedded:)
    render Organisms::WalletRegistry::CatalogComponent.new(authorization_request: use.authorization_request, use:, rulebooks: WalletRegistry::Rulebook.for_catalog.to_a, query: '', embedded:)
  end
end
