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
  ConnectedOrganization = Data.define(:organization, :certified_organization)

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
    render sign_in(signed_in: true, violation: :executive_certification_required, eligibility: connected_to(editor))
  end

  # @label 4. Certification refusée : autre entreprise choisie chez ProConnect
  def certification_for_another_company
    render sign_in(
      signed_in: true,
      violation: :executive_certification_required,
      verification: { 'status' => 'failure', 'reason' => 'siret_outside_siren' },
      eligibility: connected_to(editor)
    )
  end

  # @label 5. Dirigeant certifié pour une autre entreprise
  #
  # **Où** : un dirigeant certifié pour l’entreprise de recette du registre passe sur MGDIS.
  def executive_certified_for_another_company
    render sign_in(
      answer: 'dirigeant',
      signed_in: true,
      violation: :executive_certified_for_another_organization,
      eligibility: connected_to(editor, certified_organization: Organization.find_by(siret: '99900003000018'))
    )
  end

  # @label 6. Agent public qui a répondu dirigeant
  def public_agent_answered_as_executive
    render sign_in(
      answer: 'dirigeant',
      signed_in: true,
      violation: :public_organization_answered_as_executive,
      eligibility: connected_to(Organization.find_by(siret: '21920023500014'))
    )
  end

  # @label 7. Dirigeant connecté, pas encore certifié par ProConnect
  #
  # **Où** : une personne de MGDIS a répondu « Le dirigeant d’une entreprise » et s’est connectée,
  # sans que la certification dirigeant soit faite ou aboutisse.
  def executive_not_confirmed_yet
    render sign_in(
      answer: 'dirigeant',
      signed_in: true,
      violation: :executive_certification_required,
      eligibility: connected_to(editor)
    )
  end

  private

  def sign_in(answer: nil, violation: nil, verification: nil, eligibility: nil, signed_in: false)
    Organisms::WalletRegistry::SignInComponent.new(
      answer:,
      violation:,
      verification:,
      eligibility:,
      signed_in:
    )
  end

  def connected_to(organization, certified_organization: nil)
    ConnectedOrganization.new(organization:, certified_organization:)
  end

  def editor
    Organization.find_by(siret: '32816124500027')
  end
end
