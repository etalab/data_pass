# @label Fondement juridique (registre public)
#
# Valeur du champ « Fondement juridique » de la fiche d’une habilitation
# (`Molecules::PublicRegistry::AuthorizationFieldsComponent`). Les textes des aperçus 1 à 4 sont
# des fondements réels du fichier open data « Habilitations DataPass validées » du 01/12/2026.
#
# Mise en forme, à toutes les longueurs : une ligne vide sépare deux paragraphes, un retour à la
# ligne s’affiche comme tel, les espaces et tabulations en début de ligne disparaissent, les
# adresses web deviennent des liens qui s’ouvrent dans un nouvel onglet, avec le titre
# « [adresse] - nouvelle fenêtre ». Le texte du demandeur est échappé avant la mise en forme.
#
# Repli : seulement si le fondement dépasse 600 caractères et que la suite cachée en compte au
# moins 400 (espaces multiples comptés comme une seule). Coupe au dernier retour à la ligne entre
# le 200e et le 600e caractère, à défaut après le dernier `;` ou `:` suivi d’une espace dans le
# même intervalle, à défaut à la dernière espace avant le 400e caractère. Jamais après un point,
# qui peut finir une abréviation comme « L. ». Le début finit par « … », masqué aux lecteurs
# d’écran, puis le bouton « Afficher la suite » pilote un `fr-collapse` (le DSFR gère l’ouverture
# et `aria-expanded`). Le libellé devient « Masquer la suite », la flèche pivote et les points de
# suspension disparaissent une fois la suite dépliée.
#
# **Où** : page publique « Fiche d’une habilitation », dans la liste des champs.
class Molecules::PublicRegistry::LegalBasisComponentPreview < ApplicationPreview
  TEXTS = Pathname(__dir__).join('legal_basis_component_preview')

  # @label 1. Court
  #
  # 587 caractères, sous le seuil de 600 : affiché en entier, avec ses retours à la ligne
  # (FranceConnect, Worldline).
  #
  # **Où** : fiche d’une habilitation du registre public.
  def short
    render Molecules::PublicRegistry::LegalBasisComponent.new(text: text('worldline_587'))
  end

  # @label 2. Long, replié
  #
  # 24 930 caractères, coupé au dernier retour à la ligne avant le 600e caractère (API Particulier
  # démarche numérique, rectorat de l’académie de Paris). Cliquer sur « Afficher la suite » pour
  # déplier, puis « Masquer la suite » pour replier.
  #
  # **Où** : fiche d’une habilitation du registre public.
  def long_folded
    render Molecules::PublicRegistry::LegalBasisComponent.new(text: text('rectorat_paris_24930'))
  end

  # @label 3. Plus de 600 caractères, affiché en entier
  #
  # 774 caractères : la suite après la coupe compterait moins de 400 caractères, le texte
  # s’affiche donc en entier (FranceConnect, commune de Sceaux).
  #
  # **Où** : fiche d’une habilitation du registre public.
  def long_displayed_in_full
    render Molecules::PublicRegistry::LegalBasisComponent.new(text: text('sceaux_776'))
  end

  # @label 4. Avec adresses web
  #
  # 2 245 caractères, avec onze adresses web et des tabulations en début de ligne, replié
  # (FranceConnect, Unifiedpost Payments). Chaque adresse ouvre un nouvel onglet.
  #
  # **Où** : fiche d’une habilitation du registre public.
  def with_urls
    render Molecules::PublicRegistry::LegalBasisComponent.new(text: text('unifiedpost_2245'))
  end

  # @label 5. Vide
  #
  # Aucun fondement dans le fichier, par exemple pour HubEE : « Non renseigné », en gris.
  #
  # **Où** : fiche d’une habilitation du registre public.
  def empty
    render Molecules::PublicRegistry::LegalBasisComponent.new(text: nil)
  end

  private

  def text(name)
    TEXTS.join("#{name}.txt").read
  end
end
