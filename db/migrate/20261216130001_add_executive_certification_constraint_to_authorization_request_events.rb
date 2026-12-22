class AddExecutiveCertificationConstraintToAuthorizationRequestEvents < ActiveRecord::Migration[8.1]
  PREVIOUS_ENTITY_TYPES = {
    'refuse' => 'DenialOfAuthorization',
    'request_changes' => 'InstructorModificationRequest',
    'approve' => 'Authorization',
    'auto_generate' => 'Authorization',
    'reopen' => 'Authorization',
    'submit' => 'AuthorizationRequestChangelog',
    'admin_update' => 'AuthorizationRequestChangelog',
    'admin_change' => 'AdminChange',
    'applicant_message' => 'Message',
    'instructor_message' => 'Message',
    'revoke' => 'RevocationOfAuthorization',
    'transfer' => 'AuthorizationRequestTransfer',
    'cancel_reopening' => 'AuthorizationRequestReopeningCancellation',
    'bulk_update' => 'BulkAuthorizationRequestUpdate',
    'claim' => 'InstructorDraftRequest',
    'create_by_api' => 'AuthorizationRequestChangelog',
    'update_by_api' => 'AuthorizationRequestChangelog',
  }.freeze

  ENTITY_TYPES = PREVIOUS_ENTITY_TYPES.merge('executive_certification' => 'WalletRegistry::ExecutiveCertification').freeze

  def up
    replace_entity_type_validation(ENTITY_TYPES)
  end

  def down
    execute "DELETE FROM authorization_request_events WHERE name = 'executive_certification'"

    replace_entity_type_validation(PREVIOUS_ENTITY_TYPES)
  end

  private

  def replace_entity_type_validation(entity_types)
    conditions = entity_types.map { |name, entity_type| "(name = '#{name}' AND entity_type = '#{entity_type}')" }
    conditions << "(entity_type = 'AuthorizationRequest')"

    execute 'ALTER TABLE authorization_request_events DROP CONSTRAINT entity_type_validation'
    execute "ALTER TABLE authorization_request_events ADD CONSTRAINT entity_type_validation CHECK (#{conditions.join(' OR ')})"
  end
end
