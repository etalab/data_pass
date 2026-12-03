# @label État de l’identité de l’organisation au registre wallet
#
# L’identité de l’organisation dans son panneau, avec ce que le demandeur doit savoir de sa récupération : alerte et
# bouton de relance quand Sirene n’a pas répondu ou ne donne pas l’adresse, mention d’une adresse non publiée, renvoi
# vers l’INSEE pour corriger.
#
# **Où** : registre wallet, étape « L’organisation ».
class Molecules::WalletRegistry::IdentityStatusComponentPreview < ApplicationPreview
  # @label 1. Identité lue dans Sirene (Ville de Clamart)
  def sirene
    render_status(draft_for('21920023500014'))
  end

  # @label 2. Sirene n’a pas répondu
  def sirene_unavailable
    render_status(draft_for('21920023500014').tap { |draft| draft.organization.assign_attributes(insee_payload: nil, insee_consecutive_failures: 1) })
  end

  # @label 3. Sirene n’a pas répondu, sans droit de relancer
  def sirene_unavailable_without_retry
    render_status(draft_for('21920023500014').tap { |draft| draft.organization.assign_attributes(insee_payload: nil, insee_consecutive_failures: 1) }, can_retry: false)
  end

  private

  def render_status(authorization_request, can_retry: true)
    render Molecules::WalletRegistry::IdentityStatusComponent.new(authorization_request:, can_retry:) do
      render Molecules::WalletRegistry::OrganizationIdentityComponent.new(authorization_request:)
    end
  end

  def draft_for(siret)
    AuthorizationRequest::RegistreWallet.new(organization: Organization.find_by!(legal_entity_id: siret), form_uid: 'registre-wallet')
  end
end
