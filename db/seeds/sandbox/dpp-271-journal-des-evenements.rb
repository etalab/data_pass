# DPP-271 — le journal des événements est gardé, même quand on supprime une demande
#
# Compte : dem-dirigeant@yopmail.com (Gaspard), dirigeant certifié de MGDIS.
# - « Recette journal — brouillon à supprimer » : un brouillon au registre
#   wallet, avec son événement de création. « Supprimer » le retire de « Mes
#   demandes » comme avant : la demande est archivée, et son journal reste
#   conservé en base (visible seulement par l’équipe technique).

gaspard = User.find_by!(email: 'dem-dirigeant@yopmail.com')

draft = AuthorizationRequest::RegistreWallet.create!(
  form_uid: 'registre-wallet',
  applicant: gaspard,
  organization: gaspard.current_organization,
  state: 'draft',
  wallet_service_name: 'Recette journal — brouillon à supprimer'
)

CreateAuthorizationRequestEventModel.call(
  authorization_request: draft,
  user: gaspard,
  event_name: 'create'
)
