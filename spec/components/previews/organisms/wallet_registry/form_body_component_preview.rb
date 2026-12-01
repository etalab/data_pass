# @label Corps du formulaire du registre wallet
#
# Le corps de chaque page du formulaire du registre wallet : bandeaux, en-tête de l’étape (« Étape 1/1 », titre,
# chapô, mention des champs obligatoires) et résumé des erreurs, puis le contenu de l’étape. Il branche aussi
# l’enregistrement automatique du brouillon et le contrôle des formats à la sortie d’un champ.
#
# **Où** : registre wallet, gabarit `authorization_request_forms/registre_wallet/_form`, autour de chaque étape et
# du récapitulatif (sans l’en-tête de l’étape).
class Organisms::WalletRegistry::FormBodyComponentPreview < ApplicationPreview
  # @label 1. Étape « L’organisation »
  def organization_step
    render_body(draft)
  end

  # @label 2. Étape avec des erreurs
  def with_errors
    authorization_request = draft
    authorization_request.errors.add(:wallet_privacy_policy_url, :blank)
    authorization_request.errors.add(:wallet_not_registered_elsewhere, :accepted)

    render_body(authorization_request)
  end

  private

  def render_body(authorization_request)
    render Organisms::WalletRegistry::FormBodyComponent.new(authorization_request:, form: form_for(authorization_request), current_step: 'wallet_organization', wizard_step: true) do
      'Contenu de l’étape'
    end
  end

  def draft
    AuthorizationRequest::RegistreWallet.new(
      organization: Organization.find_by!(legal_entity_id: '21920023500014'),
      form_uid: 'registre-wallet'
    ).tap(&:copy_identity_from_sirene)
  end

  def form_for(authorization_request)
    AuthorizationRequestFormBuilder.new(
      :authorization_request_registre_wallet,
      authorization_request,
      ActionView::Base.new(ActionView::LookupContext.new([]), {}, nil),
      {}
    )
  end
end
