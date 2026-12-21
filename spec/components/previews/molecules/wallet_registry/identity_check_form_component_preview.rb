# @label Question de conformité d’un point (vérification du registre wallet)
#
# Le formulaire d’un point d’identité : « Ce point est-il conforme ? » avec ses deux choix, puis le motif
# quand le point est non conforme. L’enregistrement se fait au choix, sans bouton visible.
#
# **Où** : registre wallet, page de vérification d’une demande, onglet « Vérification ».
class Molecules::WalletRegistry::IdentityCheckFormComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::WalletIdentityPreviewData

  # @label 1. Aucun choix enregistré
  def unanswered
    verification = verification_for(CLAMART_SIRET)
    point = point_of(verification, :legal_name)

    render_form(verification, point, WalletRegistry::IdentityCheck.new(point: 'legal_name'))
  end

  # @label 2. Motif manquant : erreur reliée au champ
  def missing_reason
    verification = verification_for(CLAMART_SIRET)
    point = point_of(verification, :website)
    check = WalletRegistry::IdentityCheck.new(authorization_request: verification.authorization_request, point: 'website', result: 'non_conforming', fingerprint: point.fingerprint).tap(&:validate)

    render_form(verification, point, check, focus: true)
  end

  private

  def render_form(verification, point, check, focus: false)
    render Molecules::WalletRegistry::IdentityCheckFormComponent.new(point:, check:, authorization_request: verification.authorization_request, focus:)
  end
end
