# @label Encart « Télécharger le registre » (registre public)
#
# Bloc autonome sur fond gris (`fr-background-alt--grey fr-p-3w`) : titre `h2` en `fr-h6`, texte
# sur la publication en open data (article L114-8 du code des relations entre le public et
# l’administration, mise à jour le 1er de chaque mois) et lien vers le jeu sur data.gouv.fr
# (DPP-223, RG6).
#
# **Où** : page publique « Registre public », en bas de page, sous la pagination, à toutes les
# largeurs.
class Molecules::PublicRegistry::DownloadCalloutComponentPreview < ApplicationPreview
  # @label 1. Encart « Télécharger le registre »
  #
  # **Où** : page publique « Registre public », en bas de page.
  def default
    render Molecules::PublicRegistry::DownloadCalloutComponent.new
  end
end
