# @label Liste des utilisations prévues (étape « Les utilisations prévues » du registre wallet)
#
# Corps de l’étape : nombre de certificats d’enregistrement, une carte par utilisation (la dernière ouverte, ou celle
# où revient le demandeur), le bouton « Ajouter une utilisation prévue » et, à droite, l’aperçu de ce que verra
# l’usager.
#
# **Où** : registre wallet, étape 3.
class Organisms::WalletRegistry::IntendedUsesComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::IntendedUsesPreviewData

  # @label 1. Aucune utilisation
  def empty
    render_uses(draft_request)
  end

  # @label 2. Deux utilisations, la dernière ouverte
  def two_uses
    authorization_request = draft_request
    majority_use(authorization_request)
    account_use(authorization_request)

    render_uses(authorization_request)
  end

  # @label 3. Retour sur la première utilisation
  def back_to_first_use
    authorization_request = draft_request
    majority_use(authorization_request)
    account_use(authorization_request)

    render_uses(authorization_request, opened_use_id: '1', focus: 'name')
  end

  private

  def render_uses(authorization_request, **)
    render Organisms::WalletRegistry::IntendedUsesComponent.new(authorization_request:, form: request_form(authorization_request), **)
  end
end
