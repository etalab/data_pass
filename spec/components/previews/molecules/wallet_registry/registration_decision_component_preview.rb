# @label Décision d’inscription (vérification du registre wallet)
#
# Sous les points d’identité : le bouton « Inscrire l’organisation ». Désactivé tant qu’un point n’est pas conforme,
# avec la liste des points qui restent ; actif quand tous les points sont conformes, il ouvre une fenêtre de confirmation.
#
# **Où** : registre wallet, page de vérification d’une demande, onglet « Vérification ».
class Molecules::WalletRegistry::RegistrationDecisionComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::WalletIdentityPreviewData

  # @label 1. Des points restent à vérifier
  def points_to_verify
    render_decision({ legal_name: 'conforming', siren: 'conforming' })
  end

  # @label 2. Un point non conforme
  def one_non_conforming
    render_decision(WalletRegistry::IdentityCheck::POINTS.index_with { 'conforming' }.merge('website' => 'non_conforming'))
  end

  # @label 3. Tous les points conformes
  def all_conforming
    render_decision(WalletRegistry::IdentityCheck::POINTS.index_with { 'conforming' })
  end

  # @label 4. Décisions pas encore ouvertes
  def decisions_closed
    render_decision(WalletRegistry::IdentityCheck::POINTS.index_with { 'conforming' }, decisions_open: false)
  end

  private

  def render_decision(results, decisions_open: true)
    authorization_request = verification_for(CLAMART_SIRET).authorization_request
    unchecked = WalletRegistry::RequestVerification.new(authorization_request, latest_checks: {})
    latest_checks = results.to_h { |point, result| [point.to_s, verifier_check(point, result, reason: 'Motif de recette', fingerprint: unchecked.point_for(point).fingerprint)] }

    render Molecules::WalletRegistry::RegistrationDecisionComponent.new(verification: WalletRegistry::RequestVerification.new(authorization_request, latest_checks:), decisions_open:)
  end
end
