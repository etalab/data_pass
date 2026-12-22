# @label Point d’identité à contrôler (vérification du registre wallet)
#
# Un point de l’annexe I dans l’onglet « Vérification » : valeur, badge de sa source (gris pour une
# source fiable, jaune pour une valeur déclarée), résultat fixé par le vérificateur, aide d’une phrase
# avec son lien, puis la question « Ce point est-il conforme ? ».
#
# **Où** : registre wallet, page de vérification d’une demande, onglet « Vérification ».
class Molecules::WalletRegistry::IdentityPointComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::WalletIdentityPreviewData

  # @label 1. Nom officiel à vérifier, lien vers l’Annuaire des entreprises
  def legal_name_to_verify
    render_point(verification_for(CLAMART_SIRET), :legal_name)
  end

  # @label 2. Nom du service déclaré, sans source ni pièce
  def declared_service_name
    render_point(verification_for(CLAMART_SIRET), :service_name)
  end

  # @label 3. Adresse d’un entrepreneur individuel non diffusible
  def partially_diffused_address
    render_point(verification_for(NON_DIFFUSIBLE_SIRET), :address)
  end

  # @label 4. Site classé non conforme, avec son motif
  def non_conforming_website
    verification = verification_for(CLAMART_SIRET, wallet_website_url: 'https://www.clamart.fr')
    check = verifier_check(:website, 'non_conforming', reason: 'Le site ne mentionne pas la commune et imite celui d’une autre mairie.')

    render Molecules::WalletRegistry::IdentityPointComponent.new(point: point_of(verification, :website, check:), verification:)
  end

  # @label 5. Motif manquant : erreur reliée au champ
  def missing_reason
    verification = verification_for(CLAMART_SIRET)
    failed_check = WalletRegistry::IdentityCheck.new(authorization_request: verification.authorization_request, point: 'website', result: 'non_conforming', fingerprint: point_of(verification, :website).fingerprint).tap(&:validate)

    render Molecules::WalletRegistry::IdentityPointComponent.new(point: point_of(verification, :website), verification:, identity_check: failed_check)
  end

  # @label 6. Après l’inscription : lecture seule
  def after_decision
    verification = verification_for(CLAMART_SIRET, state: 'validated')

    render Molecules::WalletRegistry::IdentityPointComponent.new(point: point_of(verification, :legal_name, check: verifier_check(:legal_name, 'conforming')), verification:)
  end

  private

  def render_point(verification, key)
    render Molecules::WalletRegistry::IdentityPointComponent.new(point: point_of(verification, key), verification:)
  end
end
