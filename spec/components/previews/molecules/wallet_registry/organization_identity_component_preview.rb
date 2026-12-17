# @label Identité de l’organisation au registre wallet
#
# L’identité lue dans les données INSEE de l’organisation, en lecture seule : nom, forme juridique et
# NAF, badge du demandeur, SIRET, code pays, secteur
# public d’après la catégorie juridique, adresse d’établissement.
#
# **Où** : registre wallet, étape « L’organisation », puis récapitulatif et instruction.
class Molecules::WalletRegistry::OrganizationIdentityComponentPreview < ApplicationPreview
  # @label 1. Collectivité (Ville de Clamart), agent connecté
  def municipality
    render Molecules::WalletRegistry::OrganizationIdentityComponent.new(authorization_request: draft_for('21920023500014'))
  end

  # @label 2. Entreprise (MGDIS), dirigeant certifié par ProConnect
  def company_certified_executive
    render Molecules::WalletRegistry::OrganizationIdentityComponent.new(authorization_request: draft_for('32816124500027', applicant: 'dem-dirigeant@yopmail.com'))
  end

  # @label 3. Entreprise (MGDIS), certification de dirigeant expirée ou abandonnée
  def company_executive_verification_required
    render Molecules::WalletRegistry::OrganizationIdentityComponent.new(authorization_request: draft_for('32816124500027', applicant: 'dem-editeur@yopmail.com'))
  end

  private

  def draft_for(siret, applicant: nil)
    AuthorizationRequest::RegistreWallet.new(organization: Organization.find_by!(legal_entity_id: siret), applicant: User.find_by(email: applicant), form_uid: 'registre-wallet')
  end
end
