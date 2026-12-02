# @label Carte du service du registre wallet
#
# Le contenu de l’étape « Le service » : nom, identifiant proposé à partir du nom, description et habilitation en
# lecture seule, avec l’aperçu du service tel que le wallet l’affichera. Quand le nom n’est pas dans le répertoire
# Sirene, la carte demande un justificatif ; sinon, elle dit sous quelle forme Sirene connaît ce nom.
#
# **Où** : registre wallet, étape « Le service » (bloc `wallet_service`).
class Molecules::WalletRegistry::ServiceCardComponentPreview < ApplicationPreview
  # @label 1. Nom absent de Sirene : justificatif demandé
  def name_not_in_sirene
    render_card(wallet_service_name: 'Vélocité Libre-service', wallet_service_identifier: 'velocite-libre-service')
  end

  # @label 2. Nom connu de Sirene : pas de justificatif
  def name_in_sirene
    render_card(wallet_service_name: 'Mairie', wallet_service_identifier: 'mairie')
  end

  # @label 3. Étape vide
  def empty
    render_card
  end

  private

  def render_card(**attributes)
    authorization_request = AuthorizationRequest::RegistreWallet.new(
      organization: Organization.find_by!(legal_entity_id: '21920023500014'),
      form_uid: 'registre-wallet',
      **attributes
    )

    render Molecules::WalletRegistry::ServiceCardComponent.new(authorization_request:, form: form_for(authorization_request))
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
