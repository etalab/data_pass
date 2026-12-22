class AddUserForeignKeyToAuthorizationRequestEvents < ActiveRecord::Migration[8.1]
  def change
    add_foreign_key :authorization_request_events, :users, validate: false
  end
end
