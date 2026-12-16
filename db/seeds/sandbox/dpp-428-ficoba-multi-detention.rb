# DPP-428 — cadre juridique prérempli de FICOBA « Contrôle multi-détention »
#
# Compte : dem-historique@yopmail.com, deux demandes en bac à sable portant
# l’ancien cadre juridique « Article R. 221-122 du code monétaire et financier
# (version au 01/01/2026) » :
# - « DPP-428 — Habilitation validée avant l’arrêté », validée, à mettre à jour
#   pour tester le cas d’une demande de mise à jour ;
# - « DPP-428 — Demande en cours avant l’arrêté », soumise.
#
# À vérifier : les deux gardent l’ancien texte et l’ancien lien, y compris dans
# la mise à jour de l’habilitation. Une nouvelle demande est préremplie avec le
# texte citant l’arrêté du 13 novembre 2026.

applicant = User.find_by!(email: 'dem-historique@yopmail.com')
requests = Seeds::AuthorizationRequestInState.new(nil)
previous_legal_framework = {
  applicant:,
  cadre_juridique_nature: 'Article R. 221-122 du code monétaire et financier (version au 01/01/2026)',
  cadre_juridique_url: 'https://www.legifrance.gouv.fr/codes/article_lc/LEGIARTI000026462277/'
}

requests.create_validated_authorization_request(
  :api_ficoba_multi_detention_sandbox,
  attributes: previous_legal_framework.merge(intitule: 'DPP-428 — Habilitation validée avant l’arrêté')
)

requests.create_submitted_authorization_request(
  :api_ficoba_multi_detention_sandbox,
  attributes: previous_legal_framework.merge(intitule: 'DPP-428 — Demande en cours avant l’arrêté')
)
