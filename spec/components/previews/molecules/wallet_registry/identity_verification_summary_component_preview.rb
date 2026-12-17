# @label Bilan des contrôles (vérification du registre wallet)
#
# En tête de l’onglet « Vérification » : nombre de points conformes, non conformes et à vérifier.
# Bleu tant qu’un point reste à vérifier, orange dès qu’un point est non conforme, vert quand tout est conforme.
#
# **Où** : registre wallet, page de vérification d’une demande, onglet « Vérification ».
class Molecules::WalletRegistry::IdentityVerificationSummaryComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::WalletIdentityPreviewData

  # @label 1. Aucun point contrôlé
  def nothing_checked
    render_summary({})
  end

  # @label 2. Un point non conforme
  def one_non_conforming
    render_summary(legal_name: 'conforming', siren: 'conforming', website: 'non_conforming')
  end

  # @label 3. Tous les points conformes
  def all_conforming
    render_summary(WalletRegistry::IdentityCheck::POINTS.index_with { 'conforming' })
  end

  private

  def render_summary(results)
    authorization_request = verification_for(CLAMART_SIRET).authorization_request
    unchecked = WalletRegistry::IdentityVerification.new(authorization_request, latest_checks: {})
    latest_checks = results.to_h { |point, result| [point.to_s, verifier_check(point, result, reason: 'Motif de recette', fingerprint: unchecked.point_for(point).fingerprint)] }

    render Molecules::WalletRegistry::IdentityVerificationSummaryComponent.new(verification: WalletRegistry::IdentityVerification.new(authorization_request, latest_checks:))
  end
end
