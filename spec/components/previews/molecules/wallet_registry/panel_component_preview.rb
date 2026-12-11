# @label Panneau d’une étape du registre wallet
#
# Un panneau blanc sur le fond gris de l’étape, avec ou sans titre.
#
# **Où** : registre wallet, chaque étape du formulaire.
class Molecules::WalletRegistry::PanelComponentPreview < ApplicationPreview
  # @label 1. Avec un titre
  def with_title
    render Molecules::WalletRegistry::PanelComponent.new(title: 'Ce que le registre publie') do
      tag.p('Politique de confidentialité, site de l’organisation, assistance aux usagers.', class: 'fr-text--sm fr-text-mention--grey')
    end
  end

  # @label 2. Sans titre
  def without_title
    render Molecules::WalletRegistry::PanelComponent.new do
      tag.p('Je déclare que la commune de Clamart n’est enregistrée comme partie utilisatrice dans aucun autre État de l’Union.', class: 'fr-text--bold')
    end
  end
end
