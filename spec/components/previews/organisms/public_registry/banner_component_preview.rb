# @label Bandeau de tête (registre public)
#
# Section pleine largeur sur fond bleu clair (`fr-background-alt--blue-france`), contenu dans un
# `fr-container`. Dans l’ordre : titre `h1` « Registre public », chapô en `fr-text--lead` (texte
# passé en `lead:` par la page, ici celui de DPP-223, RG4), barre de recherche en grande taille et son texte
# d’aide. Titre et texte gardent les couleurs du DSFR par défaut. Le fil d’Ariane n’est pas dans
# le bandeau : la page le place au-dessus.
#
# **Où** : page publique « Registre public », sous le fil d’Ariane.
class Organisms::PublicRegistry::BannerComponentPreview < ApplicationPreview
  # @label 1. Nominal
  #
  # **Où** : page publique « Registre public », à l’ouverture.
  def default
    render Organisms::PublicRegistry::BannerComponent.new(
      lead: 'Le registre publie les habilitations en vigueur accordées dans DataPass : quelle organisation accède à quelles données, et sur quel fondement.',
      url: '#'
    )
  end
end
