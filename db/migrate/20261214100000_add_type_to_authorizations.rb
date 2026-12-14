class AddTypeToAuthorizations < ActiveRecord::Migration[8.1]
  def up
    add_column :authorizations, :type, :string, default: 'Habilitation', null: false

    execute <<~SQL.squish
      UPDATE authorizations
      SET type = 'WalletRegistration'
      WHERE authorization_request_class = 'AuthorizationRequest::RegistreWallet'
    SQL
  end

  def down
    remove_column :authorizations, :type
  end
end
