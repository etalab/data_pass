# @label Contacts (récapitulatif du registre wallet)
#
# Le bloc « Les contacts » du récapitulatif : la carte Demandeur (nom, lien avec l’organisation, email),
# puis une carte par contact déclaré, téléphones par paires de chiffres.
#
# **Où** : registre wallet, récapitulatif avant soumission, et consultation de la demande.
class Molecules::WalletRegistry::ContactsSummaryComponentPreview < ApplicationPreview
  # @label 1. Collectivité (Ville de Clamart), contacts remplis
  def municipality
    render Molecules::WalletRegistry::ContactsSummaryComponent.new(authorization_request: draft, wording_scope: 'authorization_request_forms.registre_wallet')
  end

  private

  def draft
    AuthorizationRequest::RegistreWallet.new(
      organization: Organization.find_by!(legal_entity_id: '21920023500014'),
      applicant: User.find_by!(email: 'dem-commune@yopmail.com'),
      form_uid: 'registre-wallet',
      contact_technique_given_name: 'Camille',
      contact_technique_family_name: 'Martin',
      contact_technique_email: 'camille.martin@clamart.fr',
      contact_technique_phone_number: '0146629000'
    )
  end
end
