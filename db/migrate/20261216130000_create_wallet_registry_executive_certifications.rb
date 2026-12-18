class CreateWalletRegistryExecutiveCertifications < ActiveRecord::Migration[8.1]
  def change
    create_table :wallet_registry_executive_certifications do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.references :organization, null: false, foreign_key: true, index: { name: 'idx_wallet_executive_certifications_organization' }
      t.string :siren, :siret, :sub, :acr, null: false
      t.string :amr, array: true, null: false, default: []
      t.string :pro_connect_session_id, null: false
      t.string :identity_provider_id
      t.datetime :authenticated_at
      t.datetime :certified_at, null: false
      t.string :retention_policy, null: false, default: 'registre_wallet'
      t.date :keep_until

      t.timestamps

      t.index %i[user_id organization_id pro_connect_session_id], unique: true, name: 'idx_wallet_executive_certifications_session'
    end
  end
end
