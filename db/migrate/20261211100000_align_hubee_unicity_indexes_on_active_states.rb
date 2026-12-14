class AlignHubEEUnicityIndexesOnActiveStates < ActiveRecord::Migration[8.1]
  INDEXES = {
    'index_authorization_requests_on_type_and_organization_id' => 'AuthorizationRequest::HubEECertDC',
    'index_authorization_requests_unicity_hubee_impayes_loyer' => 'AuthorizationRequest::HubEEImpayesLoyer'
  }.freeze

  def up
    replace_indexes("state NOT IN ('refused', 'revoked', 'archived')")
  end

  def down
    replace_indexes("state != 'archived'")
  end

  private

  def replace_indexes(state_condition)
    INDEXES.each do |name, type|
      remove_index :authorization_requests, name: name
      add_index :authorization_requests, %i[type organization_id], unique: true, name: name,
        where: "type = '#{type}' AND #{state_condition}"
    end
  end
end
