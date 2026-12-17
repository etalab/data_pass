class CreateWalletRegistryIdentityChecks < ActiveRecord::Migration[8.1]
  def change
    create_table :wallet_registry_identity_checks do |t|
      t.references :authorization_request, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :user, null: false, foreign_key: true
      t.string :point, null: false
      t.string :result, null: false
      t.string :fingerprint, null: false
      t.text :reason
      t.timestamps
    end
    add_index :wallet_registry_identity_checks, %i[authorization_request_id point created_at], name: 'index_wallet_registry_identity_checks_latest'
  end
end
