class AddReasonToAdminEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :admin_events, :reason, :text
  end
end
