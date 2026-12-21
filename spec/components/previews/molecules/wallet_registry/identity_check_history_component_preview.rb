# @label Contrôle d’identité dans l’historique (vérification du registre wallet)
#
# Une ligne de l’onglet « Historique » : le vérificateur, le point classé et le résultat.
# Le motif d’un point non conforme se déplie.
#
# **Où** : registre wallet, page de vérification d’une demande, onglet « Historique ».
class Molecules::WalletRegistry::IdentityCheckHistoryComponentPreview < ApplicationPreview
  include Molecules::WalletRegistry::WalletIdentityPreviewData

  # @label 1. Point conforme
  def conforming
    render_entry(verifier_check(:website, 'conforming'))
  end

  # @label 2. Point non conforme, avec son motif
  def non_conforming
    render_entry(verifier_check(:website, 'non_conforming', reason: 'Le site ne mentionne pas la commune.'))
  end

  private

  def render_entry(identity_check)
    render Molecules::WalletRegistry::IdentityCheckHistoryComponent.new(identity_check:)
  end
end
