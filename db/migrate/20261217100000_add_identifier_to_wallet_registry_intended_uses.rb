class AddIdentifierToWalletRegistryIntendedUses < ActiveRecord::Migration[8.1]
  def change
    add_column :wallet_registry_intended_uses, :identifier, :uuid, default: -> { 'gen_random_uuid()' }, null: false
    add_index :wallet_registry_intended_uses, :identifier, unique: true
  end
end
