# @label État d’un point d’identité (vérification du registre wallet)
#
# Les parties d’un point mises à jour quand son contrôle s’enregistre sans recharger le point : badge d’état, « Résultat fixé par » et « Contrôle enregistré à ».
#
# **Où** : registre wallet, page de vérification d’une demande, onglet « Vérification ».
class Molecules::WalletRegistry::IdentityPointStatusComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::WalletIdentityPreviewData

  # @label 1. Badge, point à vérifier
  def to_verify
    render_part('badge', {})
  end

  # @label 2. Résultat fixé par
  def result
    render_part('result', { 'website' => website_check })
  end

  # @label 3. Contrôle enregistré
  def saved
    render_part('saved', { 'website' => website_check })
  end

  private

  def website_check
    authorization_request = verification_for(CLAMART_SIRET).authorization_request
    point = WalletRegistry::IdentityVerification.new(authorization_request, latest_checks: {}).point_for(:website)

    verifier_check(:website, 'conforming', fingerprint: point.fingerprint)
  end

  def render_part(part, latest_checks)
    authorization_request = verification_for(CLAMART_SIRET).authorization_request
    point = WalletRegistry::IdentityVerification.new(authorization_request, latest_checks:).point_for(:website)

    render Molecules::WalletRegistry::IdentityPointStatusComponent.new(point:, part:)
  end
end
