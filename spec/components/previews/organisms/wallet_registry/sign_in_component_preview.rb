# @label Connexion au registre wallet
#
# Bloc « Pour enregistrer votre organisation » de la page de démarrage du registre des parties
# utilisatrices du wallet : refus éventuel, rappel de la réponse à « Êtes-vous : », bouton
# ProConnect et lien « Changer de réponse ».
#
# Le bouton ouvre ProConnect, ou ProConnect dirigeant quand une personne connectée doit faire
# certifier qu’elle dirige l’entreprise de sa connexion. Le parcours dirigeant dépend du flag
# `proconnect_dirigeant`.
class Organisms::WalletRegistry::SignInComponentPreview < ApplicationPreview
  # @label 1. Agent public, avant la connexion
  def signed_out_agent
    render sign_in(answer: 'agent')
  end

  # @label 2. Dirigeant, avant la connexion
  def signed_out_executive
    render sign_in(answer: 'dirigeant')
  end

  # @label 3. Entreprise connectée sans certification dirigeant
  #
  # **Où** : un agent de MGDIS a répondu « Un agent… » et s’est connecté.
  def company_without_certification
    render sign_in(signed_in: true, violation: :executive_certification_required, organization: editor)
  end

  # @label 4. Certification refusée : autre entreprise choisie chez ProConnect
  def certification_for_another_company
    render sign_in(
      signed_in: true,
      violation: :executive_certification_required,
      verification: { 'status' => 'failure', 'reason' => 'siret_outside_siren' },
      organization: editor
    )
  end

  private

  def sign_in(answer: nil, violation: nil, verification: nil, organization: nil, signed_in: false)
    Organisms::WalletRegistry::SignInComponent.new(
      answer:,
      violation:,
      verification:,
      organization:,
      signed_in:
    )
  end

  def editor
    Organization.find_by(siret: '32816124500027')
  end
end
