# DPP-444 — scopes associations SIAF d’API Entreprise
#
# Deux habilitations validées de dem-historique@yopmail.com, créées avec les
# scopes d’avant DPP-444, puis passées dans le backfill de production
# (`BackfillAssociationsMiSiafScopes`) :
#
# - « DPP-444 Subventions des associations » : reçoit le socle et les comptes
#   des associations, rien d’autre ;
# - « DPP-444 Marchés publics » : n’est pas touchée, aucun scope associations
#   SIAF.
#
# Les formulaires eux-mêmes se recettent en démarrant une nouvelle demande sur
# chaque formulaire API Entreprise : aucune donnée à préparer.

require Rails.root.join('db/migrate/20261211100000_backfill_associations_mi_siaf_scopes.rb')

dpp444_applicant = User.find_by!(email: 'dem-historique@yopmail.com')
dpp444_requests = Seeds::AuthorizationRequestInState.new(nil)
dpp444_scopes_before = %w[
  unites_legales_etablissements_insee
  associations_djepva
  data_subvention_subventions
  attestation_fiscale_dgfip
  attestation_sociale_urssaf
]

{
  api_entreprise_subventions_associations: 'DPP-444 Subventions des associations',
  api_entreprise_marches_publics: 'DPP-444 Marchés publics'
}.each do |kind, intitule|
  dpp444_requests.create_validated_authorization_request(
    kind,
    attributes: { applicant: dpp444_applicant, intitule:, scopes: dpp444_scopes_before }
  )
end

ActiveRecord::Migration.suppress_messages { BackfillAssociationsMiSiafScopes.new.migrate(:up) }
