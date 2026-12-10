# @label Filtre « Origine » (registre public)
#
# Tags sélectionnables du DSFR (`DsfrComponent::TagComponent` avec `selected:`), chacun bouton
# d’envoi d’un formulaire GET à part, qui garde la recherche en champ caché `q`. La valeur de
# chaque bouton est la sélection obtenue après le clic : `datapass`, `portefeuille-europeen`,
# `datapass,portefeuille-europeen`, ou vide si plus rien n’est choisi. La page rechargée lit
# `origine` dans l’adresse et passe la sélection en `origins:`.
#
# L’intitulé « Que souhaitez-vous consulter ? » est un paragraphe en gras, relié au groupe de tags
# par `aria-labelledby`. Le filtre s’affiche à toutes les largeurs. Navigation au clavier : Tab
# passe d’un tag à l’autre, Entrée ou Espace envoie le formulaire.
#
# **Où** : page publique « Registre public », au-dessus de la liste, sous le bandeau de tête
# (DPP-223, RG10).
class Molecules::PublicRegistry::OriginFilterComponentPreview < ApplicationPreview
  # @label 1. Aucun choix
  #
  # **Où** : page publique « Registre public », à l’ouverture.
  def none_selected
    render Molecules::PublicRegistry::OriginFilterComponent.new(url: '#')
  end

  # @label 2. « Habilitation DataPass » choisi
  #
  # **Où** : page publique « Registre public », après un choix.
  def datapass_selected
    render Molecules::PublicRegistry::OriginFilterComponent.new(url: '#', origins: ['datapass'], query: 'clamart')
  end

  # @label 3. « Partie utilisatrice du portefeuille européen » choisi
  #
  # Avant l’ouverture du registre du portefeuille européen, la page affiche alors l’alerte
  # d’ouverture à la place de la liste.
  #
  # **Où** : page publique « Registre public », après un choix.
  def wallet_selected
    render Molecules::PublicRegistry::OriginFilterComponent.new(url: '#', origins: ['portefeuille-europeen'])
  end

  # @label 4. Les deux choisis
  #
  # **Où** : page publique « Registre public », après deux choix.
  def both_selected
    render Molecules::PublicRegistry::OriginFilterComponent.new(url: '#', origins: %w[datapass portefeuille-europeen])
  end
end
