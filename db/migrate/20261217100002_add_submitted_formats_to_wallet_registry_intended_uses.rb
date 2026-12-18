class AddSubmittedFormatsToWalletRegistryIntendedUses < ActiveRecord::Migration[8.1]
  def change
    change_table :wallet_registry_intended_use_rulebooks, bulk: true do |t|
      t.string :sd_jwt_vct, :mdoc_doctype
      t.datetime :formats_copied_at
    end

    change_table :wallet_registry_intended_use_claims, bulk: true do |t|
      t.string :sd_jwt_path, :mdoc_path, array: true
    end

    reversible { |direction| direction.up { copy_formats_of_submitted_requests } }
  end

  private

  def copy_formats_of_submitted_requests
    copy_formats_of_submitted_rulebooks
    copy_paths_of_submitted_claims
  end

  def copy_formats_of_submitted_rulebooks
    execute <<~SQL.squish
      UPDATE wallet_registry_intended_use_rulebooks requested
      SET sd_jwt_vct = rulebooks.format_sd_jwt_vct,
          mdoc_doctype = rulebooks.format_mdoc_doctype,
          formats_copied_at = authorization_requests.last_submitted_at
      FROM wallet_registry_rulebooks rulebooks, wallet_registry_intended_uses uses, authorization_requests
      WHERE rulebooks.id = requested.rulebook_id
        AND uses.id = requested.intended_use_id
        AND authorization_requests.id = uses.authorization_request_id
        AND authorization_requests.last_submitted_at IS NOT NULL
    SQL
  end

  def copy_paths_of_submitted_claims
    execute <<~SQL.squish
      UPDATE wallet_registry_intended_use_claims requested
      SET sd_jwt_path = claims.sd_jwt_path, mdoc_path = claims.mdoc_path
      FROM wallet_registry_rulebook_claims claims, wallet_registry_intended_use_rulebooks requested_rulebooks
      WHERE claims.id = requested.rulebook_claim_id
        AND requested_rulebooks.id = requested.intended_use_rulebook_id
        AND requested_rulebooks.formats_copied_at IS NOT NULL
    SQL
  end
end
