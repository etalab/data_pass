class AddRetentionToAuthorizationRequestEvents < ActiveRecord::Migration[8.1]
  def up
    change_table :authorization_request_events, bulk: true do |t|
      t.string :retention_policy, null: false, default: 'datapass'
      t.date :keep_until
      t.index %i[retention_policy keep_until], name: 'idx_auth_req_events_retention'
    end

    execute <<~SQL.squish
      UPDATE authorization_request_events
      SET retention_policy = 'registre_wallet'
      FROM authorization_requests
      WHERE authorization_requests.id = authorization_request_events.authorization_request_id
        AND authorization_requests.type = 'AuthorizationRequest::RegistreWallet'
    SQL
  end

  def down
    change_table :authorization_request_events, bulk: true do |t|
      t.remove_index name: 'idx_auth_req_events_retention'
      t.remove :keep_until, :retention_policy
    end
  end
end
