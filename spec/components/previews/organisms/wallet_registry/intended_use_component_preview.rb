# @label Carte d’une utilisation prévue (étape « Les utilisations prévues » du registre wallet)
#
# Carte d’une utilisation prévue : en-tête avec le nom, les totaux et les boutons « Supprimer » et « Replier », puis la
# finalité, la politique de confidentialité, les données demandées et la période.
#
# **Où** : registre wallet, étape 3, une carte par utilisation prévue.
class Organisms::WalletRegistry::IntendedUseComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::IntendedUsesPreviewData

  # @label 1. Utilisation remplie
  def filled
    render Organisms::WalletRegistry::IntendedUseComponent.new(form: use_form(majority_use), open: true)
  end

  # @label 2. Utilisation qui vient d’être ajoutée
  def blank
    render Organisms::WalletRegistry::IntendedUseComponent.new(form: use_form(blank_use), open: true, focus: 'name')
  end

  # @label 3. Erreurs après « Suivant »
  def with_errors
    use = blank_use
    use.validate

    render Organisms::WalletRegistry::IntendedUseComponent.new(form: use_form(use), open: true)
  end
end
