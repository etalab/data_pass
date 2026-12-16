class AddRevokedAtToWalletRegistryIntendedUses < ActiveRecord::Migration[8.1]
  def change
    add_column :wallet_registry_intended_uses, :revoked_at, :datetime
  end
end
