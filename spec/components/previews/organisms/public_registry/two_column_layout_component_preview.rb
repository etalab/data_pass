# @label Mise en page à deux colonnes (registre public)
#
# Grille DSFR à deux colonnes (`fr-grid-row fr-grid-row--gutters`) : colonne principale en
# `fr-col-12 fr-col-lg-8`, colonne latérale en `fr-col-12 fr-col-lg-4`. Sous 992 px (point `lg`
# du DSFR), une seule colonne : la colonne latérale passe sous la principale. Le contenu se passe
# par les emplacements `with_main` et `with_aside` ; sans `with_aside`, seule la colonne
# principale est rendue.
#
# **Où** : page publique « Fiche d’une habilitation » (champs à gauche, encart « Source » à
# droite). La liste du registre public est sur une seule colonne et n’utilise pas ce composant.
class Organisms::PublicRegistry::TwoColumnLayoutComponentPreview < ApplicationPreview
  # @label 1. Fiche : champs et encart « Source »
  #
  # Sous 992 px, l’encart « Source » passe sous la liste des champs.
  #
  # **Où** : page publique « Fiche d’une habilitation ».
  def authorization
    render_with_template(template: 'organisms/public_registry/two_column_layout_component_preview/authorization')
  end
end
