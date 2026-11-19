# @label Contacts (récapitulatif du registre wallet)
#
# Le bloc « Les contacts » du récapitulatif : la carte Demandeur (nom, lien avec l’organisation, email),
# puis une carte par contact déclaré, téléphones par paires de chiffres.
#
# **Où** : registre wallet, récapitulatif avant soumission, et consultation de la demande.
class Molecules::WalletRegistry::ContactsSummaryComponentPreview < ApplicationPreview
  # @label 1. Collectivité (Ville de Clamart), contacts remplis
  def municipality
    render Molecules::WalletRegistry::ContactsSummaryComponent.new(authorization_request: draft)
  end

  private

  def draft
    AuthorizationRequest::RegistreWallet.new(
      organization: Organization.find_by!(legal_entity_id: '21920023500014'),
      applicant: User.find_by!(email: 'dem-commune@yopmail.com'),
      form_uid: 'registre-wallet',
      wallet_technical_contact_given_name: 'Camille',
      wallet_technical_contact_family_name: 'Martin',
      wallet_technical_contact_email: 'camille.martin@clamart.fr',
      wallet_technical_contact_phone_number: '0146629000'
    ).tap(&:copy_identity_from_sources)
  end
end
