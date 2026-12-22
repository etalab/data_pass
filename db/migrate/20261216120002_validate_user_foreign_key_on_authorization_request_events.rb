class ValidateUserForeignKeyOnAuthorizationRequestEvents < ActiveRecord::Migration[8.1]
  def change
    validate_foreign_key :authorization_request_events, :users
  end
end
