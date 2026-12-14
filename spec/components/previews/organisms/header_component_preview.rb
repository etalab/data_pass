# @label En-tête du site
#
# En-tête DSFR de toutes les pages : titre et slogan du site (ou du sous-domaine), logo du
# fournisseur de données quand la page le demande, outils et menu.
#
# Un visiteur déconnecté voit le menu public et le bouton « Se connecter ». Sur les pages du
# registre des parties utilisatrices du wallet, il ne voit ni menu ni outils : la page est la
# porte d’entrée du registre.
class Organisms::HeaderComponentPreview < ApplicationPreview
  # @label 1. Visiteur déconnecté
  def signed_out
    render Organisms::HeaderComponent.new(signed_in: false, subdomain: nil, definition: nil)
  end

  # @label 2. Visiteur déconnecté sur le registre wallet
  def signed_out_on_wallet_registry
    render Organisms::HeaderComponent.new(signed_in: false, subdomain: nil, definition: AuthorizationDefinition.find('registre_wallet'))
  end

  # @label 3. Page de démarrage avec le logo du fournisseur
  #
  # **Où** : page de démarrage d’une demande API Entreprise.
  def with_provider_logo
    render Organisms::HeaderComponent.new(
      signed_in: false,
      subdomain: nil,
      definition: AuthorizationDefinition.find('api_entreprise'),
      provider_logo_requested: true
    )
  end
end
