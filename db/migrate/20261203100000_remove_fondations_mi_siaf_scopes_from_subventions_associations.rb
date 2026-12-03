class RemoveFondationsMiSiafScopesFromSubventionsAssociations < ActiveRecord::Migration[8.1]
  FORM_UID = 'api-entreprise-subventions-associations'.freeze
  REMOVED_SCOPES = %w[fondations_mi_siaf fondations_mi_siaf_comptes].freeze

  def up = REMOVED_SCOPES.each { |scope| removal(scope).down }

  def down; end

  private

  def removal(scope)
    ScopeBackfillService.new(
      %w[AuthorizationRequest::APIEntreprise],
      added_scope: scope,
      when_any_of: [],
      form_uids: [FORM_UID]
    )
  end
end
