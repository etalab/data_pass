class BackfillAssociationsMiSiafScopes < ActiveRecord::Migration[8.1]
  FORM_UIDS = %w[api-entreprise-subventions-associations].freeze
  ADDED_SCOPES = %w[associations_mi_siaf associations_mi_siaf_comptes].freeze

  def up = backfills.each(&:up)
  def down = backfills.reverse_each(&:down)

  private

  def backfills
    ADDED_SCOPES.map do |added_scope|
      ScopeBackfillService.new(
        %w[AuthorizationRequest::APIEntreprise],
        added_scope:,
        when_any_of: api_entreprise_scopes - [added_scope],
        form_uids: FORM_UIDS
      )
    end
  end

  def api_entreprise_scopes
    AuthorizationDefinition.find('api_entreprise').scopes.map(&:value)
  end
end
