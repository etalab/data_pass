# DPP-511 — transfert en libre-service désactivé
#
# Une demande « Formulaire d'accès au Quotient Familial » soumise par
# dem-historique@yopmail.com, visible de sa collègue dem-commune@yopmail.com :
# les seeds n’en contiennent pas d’autre. Elle reste soumise, car la valider
# enverrait la notification destinée à HubEE.
#
# API Entreprise et API Particulier se recettent sur les demandes des seeds.

Seeds::AuthorizationRequestInState.new(nil).create_submitted_authorization_request(
  :formulaire_qf,
  attributes: { applicant: User.find_by!(email: 'dem-historique@yopmail.com') }
)
