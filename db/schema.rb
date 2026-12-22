# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_17_100001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "hstore"
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"
  enable_extension "unaccent"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admin_changes", force: :cascade do |t|
    t.bigint "authorization_request_id", null: false
    t.text "public_reason", null: false
    t.text "private_reason"
    t.json "diff", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["authorization_request_id"], name: "index_admin_changes_on_authorization_request_id"
  end

  create_table "admin_events", force: :cascade do |t|
    t.bigint "admin_id", null: false
    t.json "after_attributes", default: {}
    t.json "before_attributes", default: {}
    t.datetime "created_at", null: false
    t.bigint "entity_id", null: false
    t.string "entity_type", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_id"], name: "index_admin_events_on_admin_id"
    t.index ["entity_type", "entity_id"], name: "index_admin_events_on_entity"
  end

  create_table "api_access_grants", force: :cascade do |t|
    t.bigint "oauth_application_id", null: false
    t.string "oauth_application_name", null: false
    t.bigint "data_provider_id", null: false
    t.string "action", null: false
    t.bigint "granted_by_id"
    t.string "granted_by_email", null: false
    t.text "grant_reason", null: false
    t.datetime "granted_at", null: false
    t.bigint "revoked_by_id"
    t.string "revoked_by_email"
    t.boolean "revoked_automatically", default: false, null: false
    t.text "revoke_reason"
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["data_provider_id"], name: "index_api_access_grants_on_data_provider_id"
    t.index ["oauth_application_id", "data_provider_id", "action"], name: "index_api_access_grants_on_active_grant", unique: true, where: "(revoked_at IS NULL)"
    t.index ["oauth_application_id"], name: "index_api_access_grants_on_oauth_application_id"
    t.check_constraint "(revoked_at IS NULL) = (revoked_by_email IS NULL AND NOT revoked_automatically)", name: "api_access_grants_revocation_is_complete"
  end

  create_table "authorization_documents", force: :cascade do |t|
    t.bigint "authorization_id", null: false
    t.datetime "created_at", null: false
    t.string "identifier", null: false
    t.datetime "updated_at", null: false
    t.index ["authorization_id"], name: "index_authorization_documents_on_authorization_id"
  end

  create_table "authorization_request_changelogs", force: :cascade do |t|
    t.bigint "authorization_request_id", null: false
    t.datetime "created_at", null: false
    t.json "diff", default: {}
    t.boolean "legacy", default: false
    t.datetime "updated_at", null: false
    t.index ["authorization_request_id"], name: "idx_on_authorization_request_id_b550d70011"
  end

  create_table "authorization_request_events", force: :cascade do |t|
    t.bigint "authorization_request_id"
    t.datetime "created_at", null: false
    t.bigint "entity_id", null: false
    t.string "entity_type", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.string "api_application_name"
    t.boolean "notifications_disabled", default: false, null: false
    t.string "retention_policy", default: "datapass", null: false
    t.date "keep_until"
    t.index ["authorization_request_id"], name: "index_authorization_request_events_on_authorization_request_id"
    t.index ["entity_type", "entity_id"], name: "index_authorization_request_events_on_entity"
    t.index ["name", "authorization_request_id", "created_at"], name: "idx_auth_req_events_name_request_id_created_at"
    t.index ["name", "created_at"], name: "idx_auth_req_events_name_created_at"
    t.index ["retention_policy", "keep_until"], name: "idx_auth_req_events_retention"
    t.index ["user_id"], name: "index_authorization_request_events_on_user_id"
    t.check_constraint "name::text !~~ 'system_%'::text AND user_id IS NOT NULL OR name::text ~~ 'system_%'::text", name: "user_id_not_null_unless_system_event"
    t.check_constraint "name::text = 'bulk_update'::text AND authorization_request_id IS NULL OR name::text <> 'bulk_update'::text AND authorization_request_id IS NOT NULL", name: "authorization_request_events_auth_req_id_not_null_except_bulk"
    t.check_constraint "name::text = 'refuse'::text AND entity_type::text = 'DenialOfAuthorization'::text OR name::text = 'request_changes'::text AND entity_type::text = 'InstructorModificationRequest'::text OR name::text = 'approve'::text AND entity_type::text = 'Authorization'::text OR name::text = 'auto_generate'::text AND entity_type::text = 'Authorization'::text OR name::text = 'reopen'::text AND entity_type::text = 'Authorization'::text OR name::text = 'submit'::text AND entity_type::text = 'AuthorizationRequestChangelog'::text OR name::text = 'admin_update'::text AND entity_type::text = 'AuthorizationRequestChangelog'::text OR name::text = 'admin_change'::text AND entity_type::text = 'AdminChange'::text OR name::text = 'applicant_message'::text AND entity_type::text = 'Message'::text OR name::text = 'instructor_message'::text AND entity_type::text = 'Message'::text OR name::text = 'revoke'::text AND entity_type::text = 'RevocationOfAuthorization'::text OR name::text = 'transfer'::text AND entity_type::text = 'AuthorizationRequestTransfer'::text OR name::text = 'cancel_reopening'::text AND entity_type::text = 'AuthorizationRequestReopeningCancellation'::text OR name::text = 'bulk_update'::text AND entity_type::text = 'BulkAuthorizationRequestUpdate'::text OR name::text = 'claim'::text AND entity_type::text = 'InstructorDraftRequest'::text OR name::text = 'create_by_api'::text AND entity_type::text = 'AuthorizationRequestChangelog'::text OR name::text = 'update_by_api'::text AND entity_type::text = 'AuthorizationRequestChangelog'::text OR name::text = 'executive_certification'::text AND entity_type::text = 'WalletRegistry::ExecutiveCertification'::text OR entity_type::text = 'AuthorizationRequest'::text", name: "entity_type_validation"
  end

  create_table "authorization_request_reopening_cancellations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "reason"
    t.bigint "request_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["request_id"], name: "idx_on_request_id_55ede89cb9"
    t.index ["user_id"], name: "index_authorization_request_reopening_cancellations_on_user_id"
  end

  create_table "authorization_request_transfers", force: :cascade do |t|
    t.bigint "authorization_request_id", null: false
    t.datetime "created_at", null: false
    t.bigint "from_id", null: false
    t.string "from_type", null: false
    t.bigint "to_id", null: false
    t.string "to_type", null: false
    t.datetime "updated_at", null: false
    t.index ["authorization_request_id"], name: "idx_on_authorization_request_id_a4275ef675"
    t.index ["from_id"], name: "index_authorization_request_transfers_on_from_id"
    t.index ["to_id"], name: "index_authorization_request_transfers_on_to_id"
  end

  create_table "authorization_requests", force: :cascade do |t|
    t.integer "applicant_id", null: false
    t.integer "copied_from_request_id"
    t.datetime "created_at", null: false
    t.hstore "data", default: {}
    t.boolean "data_protection_officer_informed", default: false, null: false
    t.boolean "dirty_from_v1", default: false
    t.string "external_provider_id"
    t.string "form_uid", null: false
    t.datetime "last_submitted_at"
    t.datetime "last_validated_at"
    t.bigint "organization_id", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }
    t.text "raw_attributes_from_v1"
    t.datetime "reopened_at"
    t.boolean "reopening", default: false
    t.string "state", default: "draft", null: false
    t.boolean "terms_of_service_accepted", default: false, null: false
    t.string "type", null: false
    t.datetime "updated_at", null: false
    t.jsonb "metadata", default: {}, null: false
    t.index ["applicant_id"], name: "index_authorization_requests_on_applicant_id"
    t.index ["copied_from_request_id"], name: "idx_authorization_requests_copied_from_request_id"
    t.index ["form_uid"], name: "index_authorization_requests_on_form_uid"
    t.index ["organization_id"], name: "index_authorization_requests_on_organization_id"
    t.index ["public_id"], name: "index_authorization_requests_on_public_id"
    t.index ["type", "organization_id"], name: "index_authorization_requests_on_type_and_organization_id", unique: true, where: "(((type)::text = 'AuthorizationRequest::HubEECertDC'::text) AND ((state)::text <> ALL (ARRAY[('refused'::character varying)::text, ('revoked'::character varying)::text, ('archived'::character varying)::text])))"
    t.index ["type", "organization_id"], name: "index_authorization_requests_unicity_hubee_impayes_loyer", unique: true, where: "(((type)::text = 'AuthorizationRequest::HubEEImpayesLoyer'::text) AND ((state)::text <> ALL (ARRAY[('refused'::character varying)::text, ('revoked'::character varying)::text, ('archived'::character varying)::text])))"
    t.index ["type"], name: "index_authorization_requests_on_type"
  end

  create_table "authorizations", force: :cascade do |t|
    t.bigint "applicant_id", null: false
    t.string "authorization_request_class", null: false
    t.datetime "created_at", null: false
    t.hstore "data", default: {}, null: false
    t.bigint "request_id", null: false
    t.boolean "revoked", default: false
    t.string "slug"
    t.string "state"
    t.datetime "updated_at", null: false
    t.text "message"
    t.bigint "parent_authorization_id"
    t.string "form_uid"
    t.string "type", default: "Habilitation", null: false
    t.index "((data -> 'france_connect_authorization_id'::text))", name: "idx_authorizations_fc_auth_id", where: "(data ? 'france_connect_authorization_id'::text)"
    t.index ["applicant_id"], name: "index_authorizations_on_applicant_id"
    t.index ["parent_authorization_id"], name: "index_authorizations_on_parent_authorization_id"
    t.index ["request_id"], name: "index_authorizations_on_request_id"
    t.index ["slug", "request_id"], name: "index_authorizations_on_slug_and_request_id", unique: true
    t.index ["state"], name: "index_authorizations_on_state"
  end

  create_table "bulk_authorization_request_update_notification_reads", force: :cascade do |t|
    t.bigint "bulk_authorization_request_update_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["bulk_authorization_request_update_id", "user_id"], name: "idx_on_bulk_authorization_request_update_id_user_id_bc2529b038", unique: true
    t.index ["bulk_authorization_request_update_id"], name: "idx_on_bulk_authorization_request_update_id_d1444698b3"
    t.index ["user_id"], name: "idx_on_user_id_902915981d"
  end

  create_table "bulk_authorization_request_updates", force: :cascade do |t|
    t.date "application_date", null: false
    t.string "authorization_definition_uid", null: false
    t.datetime "created_at", null: false
    t.string "reason", null: false
    t.datetime "updated_at", null: false
  end

  create_table "data_providers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "link", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.jsonb "api_contract_options", default: {}, null: false
    t.index ["slug"], name: "index_data_providers_on_slug", unique: true
  end

  create_table "denial_of_authorizations", force: :cascade do |t|
    t.bigint "authorization_request_id", null: false
    t.datetime "created_at", null: false
    t.string "reason", null: false
    t.datetime "updated_at", null: false
    t.index ["authorization_request_id"], name: "index_denial_of_authorizations_on_authorization_request_id"
  end

  create_table "form_templates", force: :cascade do |t|
    t.string "slug", null: false
    t.bigint "habilitation_type_id", null: false
    t.string "service_provider_id"
    t.string "name"
    t.text "description"
    t.text "introduction"
    t.string "use_case"
    t.boolean "default", default: false, null: false
    t.boolean "public", default: true, null: false
    t.boolean "startable_by_applicant", default: true, null: false
    t.boolean "single_page_view", default: false, null: false
    t.jsonb "steps", default: [], null: false
    t.jsonb "static_blocks", default: [], null: false
    t.jsonb "scopes_config", default: {}, null: false
    t.jsonb "initialize_with", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["habilitation_type_id"], name: "index_form_templates_on_habilitation_type_id"
    t.index ["habilitation_type_id"], name: "index_one_default_form_template_per_habilitation_type", unique: true, where: "\"default\""
    t.index ["slug"], name: "index_form_templates_on_slug", unique: true
  end

  create_table "good_job_batches", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "callback_priority"
    t.text "callback_queue_name"
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "discarded_at"
    t.datetime "enqueued_at"
    t.datetime "finished_at"
    t.text "on_discard"
    t.text "on_finish"
    t.text "on_success"
    t.jsonb "serialized_properties"
    t.datetime "updated_at", null: false
  end

  create_table "good_job_executions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "active_job_id", null: false
    t.datetime "created_at", null: false
    t.interval "duration"
    t.text "error"
    t.text "error_backtrace", array: true
    t.integer "error_event", limit: 2
    t.datetime "finished_at"
    t.text "job_class"
    t.uuid "process_id"
    t.text "queue_name"
    t.datetime "scheduled_at"
    t.jsonb "serialized_params"
    t.datetime "updated_at", null: false
    t.index ["active_job_id", "created_at"], name: "index_good_job_executions_on_active_job_id_and_created_at"
    t.index ["process_id", "created_at"], name: "index_good_job_executions_on_process_id_and_created_at"
  end

  create_table "good_job_processes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "lock_type", limit: 2
    t.jsonb "state"
    t.datetime "updated_at", null: false
  end

  create_table "good_job_settings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "key"
    t.datetime "updated_at", null: false
    t.jsonb "value"
    t.index ["key"], name: "index_good_job_settings_on_key", unique: true
  end

  create_table "good_jobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "active_job_id"
    t.uuid "batch_callback_id"
    t.uuid "batch_id"
    t.text "concurrency_key"
    t.datetime "created_at", null: false
    t.datetime "cron_at"
    t.text "cron_key"
    t.text "error"
    t.integer "error_event", limit: 2
    t.integer "executions_count"
    t.datetime "finished_at"
    t.boolean "is_discrete"
    t.text "job_class"
    t.text "labels", array: true
    t.datetime "locked_at"
    t.uuid "locked_by_id"
    t.datetime "performed_at"
    t.integer "priority"
    t.text "queue_name"
    t.uuid "retried_good_job_id"
    t.datetime "scheduled_at"
    t.jsonb "serialized_params"
    t.datetime "updated_at", null: false
    t.index ["active_job_id", "created_at"], name: "index_good_jobs_on_active_job_id_and_created_at"
    t.index ["batch_callback_id"], name: "index_good_jobs_on_batch_callback_id", where: "(batch_callback_id IS NOT NULL)"
    t.index ["batch_id"], name: "index_good_jobs_on_batch_id", where: "(batch_id IS NOT NULL)"
    t.index ["concurrency_key"], name: "index_good_jobs_on_concurrency_key_when_unfinished", where: "(finished_at IS NULL)"
    t.index ["cron_key", "created_at"], name: "index_good_jobs_on_cron_key_and_created_at_cond", where: "(cron_key IS NOT NULL)"
    t.index ["cron_key", "cron_at"], name: "index_good_jobs_on_cron_key_and_cron_at_cond", unique: true, where: "(cron_key IS NOT NULL)"
    t.index ["finished_at"], name: "index_good_jobs_jobs_on_finished_at", where: "((retried_good_job_id IS NULL) AND (finished_at IS NOT NULL))"
    t.index ["labels"], name: "index_good_jobs_on_labels", where: "(labels IS NOT NULL)", using: :gin
    t.index ["locked_by_id"], name: "index_good_jobs_on_locked_by_id", where: "(locked_by_id IS NOT NULL)"
    t.index ["priority", "created_at"], name: "index_good_job_jobs_for_candidate_lookup", where: "(finished_at IS NULL)"
    t.index ["priority", "created_at"], name: "index_good_jobs_jobs_on_priority_created_at_when_unfinished", order: { priority: "DESC NULLS LAST" }, where: "(finished_at IS NULL)"
    t.index ["priority", "scheduled_at"], name: "index_good_jobs_on_priority_scheduled_at_unfinished_unlocked", where: "((finished_at IS NULL) AND (locked_by_id IS NULL))"
    t.index ["queue_name", "scheduled_at"], name: "index_good_jobs_on_queue_name_and_scheduled_at", where: "(finished_at IS NULL)"
    t.index ["scheduled_at"], name: "index_good_jobs_on_scheduled_at", where: "(finished_at IS NULL)"
  end

  create_table "habilitation_types", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.text "description"
    t.string "link"
    t.string "access_link"
    t.string "cgu_link"
    t.string "support_email"
    t.string "kind", default: "api", null: false
    t.bigint "data_provider_id", null: false
    t.jsonb "scopes", default: [], null: false
    t.jsonb "blocks", default: [], null: false
    t.jsonb "features", default: {}, null: false
    t.jsonb "contact_types", default: [], null: false
    t.jsonb "custom_labels", default: {}, null: false
    t.text "form_introduction"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["data_provider_id"], name: "index_habilitation_types_on_data_provider_id"
    t.index ["slug"], name: "index_habilitation_types_on_slug", unique: true
  end

  create_table "impersonation_actions", force: :cascade do |t|
    t.string "action", null: false
    t.string "controller", null: false
    t.datetime "created_at", null: false
    t.bigint "impersonation_id", null: false
    t.integer "model_id", null: false
    t.string "model_type", null: false
    t.datetime "updated_at", null: false
    t.index ["impersonation_id"], name: "index_impersonation_actions_on_impersonation_id"
  end

  create_table "impersonations", force: :cascade do |t|
    t.bigint "admin_id", null: false
    t.datetime "created_at", null: false
    t.datetime "finished_at"
    t.text "reason", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["admin_id"], name: "index_impersonations_on_admin_id"
    t.index ["user_id"], name: "index_impersonations_on_user_id"
  end

  create_table "instructor_draft_request_documents", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "identifier", null: false
    t.bigint "instructor_draft_request_id", null: false
    t.datetime "updated_at", null: false
    t.index ["instructor_draft_request_id"], name: "idx_on_instructor_draft_request_id_2e20efae30"
  end

  create_table "instructor_draft_requests", force: :cascade do |t|
    t.integer "applicant_id"
    t.string "authorization_request_class", null: false
    t.boolean "claimed", default: false, null: false
    t.text "comment"
    t.datetime "created_at", null: false
    t.hstore "data", null: false
    t.string "form_uid", null: false
    t.bigint "instructor_id", null: false
    t.integer "organization_id"
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.datetime "updated_at", null: false
    t.index ["instructor_id"], name: "index_instructor_draft_requests_on_instructor_id"
  end

  create_table "instructor_modification_requests", force: :cascade do |t|
    t.bigint "authorization_request_id", null: false
    t.datetime "created_at", null: false
    t.string "reason", null: false
    t.datetime "updated_at", null: false
    t.index ["authorization_request_id"], name: "idx_on_authorization_request_id_a222f7b7d6"
  end

  create_table "malware_scans", force: :cascade do |t|
    t.datetime "analyzed_at", precision: nil
    t.bigint "attachment_id", null: false
    t.datetime "created_at", null: false
    t.integer "safety_state", default: 0, null: false
    t.string "sha256"
    t.datetime "updated_at", null: false
    t.index ["attachment_id"], name: "index_malware_scans_on_attachment_id"
    t.index ["sha256"], name: "index_malware_scans_on_sha256"
  end

  create_table "message_templates", force: :cascade do |t|
    t.string "authorization_definition_uid", null: false
    t.integer "template_type", null: false
    t.string "title", limit: 50, null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["authorization_definition_uid", "template_type"], name: "idx_on_authorization_definition_uid_template_type_7b33b333b3"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "authorization_request_id", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.bigint "from_id", null: false
    t.datetime "read_at"
    t.datetime "sent_at"
    t.datetime "updated_at", null: false
    t.index ["authorization_request_id"], name: "index_messages_on_authorization_request_id"
    t.index ["from_id"], name: "index_messages_on_from_id"
  end

  create_table "oauth_access_grants", force: :cascade do |t|
    t.bigint "application_id", null: false
    t.datetime "created_at", null: false
    t.integer "expires_in", null: false
    t.text "redirect_uri", null: false
    t.bigint "resource_owner_id", null: false
    t.datetime "revoked_at"
    t.string "scopes", default: "", null: false
    t.string "token", null: false
    t.index ["application_id"], name: "index_oauth_access_grants_on_application_id"
    t.index ["resource_owner_id"], name: "index_oauth_access_grants_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_grants_on_token", unique: true
  end

  create_table "oauth_access_tokens", force: :cascade do |t|
    t.bigint "application_id", null: false
    t.datetime "created_at", null: false
    t.integer "expires_in"
    t.string "previous_refresh_token", default: "", null: false
    t.string "refresh_token"
    t.bigint "resource_owner_id"
    t.datetime "revoked_at"
    t.string "scopes"
    t.string "token", null: false
    t.index ["application_id"], name: "index_oauth_access_tokens_on_application_id"
    t.index ["refresh_token"], name: "index_oauth_access_tokens_on_refresh_token", unique: true
    t.index ["resource_owner_id"], name: "index_oauth_access_tokens_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_tokens_on_token", unique: true
  end

  create_table "oauth_applications", force: :cascade do |t|
    t.boolean "confidential", default: true, null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "owner_id"
    t.string "owner_type"
    t.text "redirect_uri"
    t.string "scopes", default: "", null: false
    t.string "secret", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id", "owner_type"], name: "index_oauth_applications_on_owner_id_and_owner_type"
    t.index ["uid"], name: "index_oauth_applications_on_uid", unique: true
  end

  create_table "organizations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "extra_legal_entity_infos"
    t.jsonb "insee_payload"
    t.datetime "last_insee_payload_updated_at"
    t.datetime "last_mon_compte_pro_updated_at"
    t.datetime "last_proconnect_updated_at"
    t.string "legal_entity_id", null: false
    t.string "legal_entity_registry", default: "insee_sirene", null: false
    t.jsonb "mon_compte_pro_payload", default: {}
    t.jsonb "proconnect_payload", default: {}
    t.string "siret"
    t.datetime "updated_at", null: false
    t.integer "insee_consecutive_failures", default: 0, null: false
    t.index "((((insee_payload -> 'etablissement'::text) -> 'uniteLegale'::text) ->> 'denominationUniteLegale'::text))", name: "index_organizations_on_denomination_unite_legale"
    t.index ["legal_entity_id", "legal_entity_registry"], name: "idx_on_legal_entity_id_legal_entity_registry_7d149bf422", unique: true
  end

  create_table "organizations_users", id: false, force: :cascade do |t|
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.boolean "current", default: false, null: false
    t.string "identity_federator", default: "mon_compte_pro", null: false
    t.string "identity_provider_uid", default: "71144ab3-ee1a-4401-b7b3-79b44f7daeeb"
    t.boolean "manual", default: false, null: false
    t.bigint "organization_id"
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.bigint "user_id"
    t.boolean "verified", default: true, null: false
    t.string "verified_reason"
    t.datetime "dirigeant_verified_at"
    t.index ["organization_id", "user_id"], name: "index_organizations_users_on_organization_id_and_user_id", unique: true
    t.index ["organization_id"], name: "index_organizations_users_on_organization_id"
    t.index ["user_id", "current"], name: "index_organizations_users_on_user_id_and_current", where: "(current = true)"
    t.index ["user_id"], name: "index_organizations_users_on_user_id"
    t.check_constraint "identity_federator::text = 'unknown'::text AND identity_provider_uid IS NULL OR identity_federator::text <> 'unknown'::text AND identity_provider_uid IS NOT NULL", name: "organizations_users_identity_provider_uid_null"
  end

  create_table "rails_pulse_job_runs", force: :cascade do |t|
    t.bigint "job_id", null: false, comment: "Link to job definition"
    t.string "run_id", null: false, comment: "Adapter specific run id"
    t.decimal "duration", precision: 15, scale: 6, comment: "Execution duration in milliseconds"
    t.string "status", null: false, comment: "Execution status"
    t.string "error_class", comment: "Error class name"
    t.text "error_message", comment: "Error message"
    t.integer "attempts", default: 0, null: false, comment: "Retry attempts"
    t.datetime "occurred_at", precision: nil, null: false, comment: "When the job started"
    t.datetime "enqueued_at", precision: nil, comment: "When the job was enqueued"
    t.text "arguments", comment: "Serialized arguments"
    t.string "adapter", comment: "Queue adapter"
    t.text "tags", comment: "Execution tags"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["job_id", "occurred_at"], name: "index_rails_pulse_job_runs_on_job_and_occurred"
    t.index ["job_id", "status"], name: "index_rails_pulse_job_runs_on_job_and_status"
    t.index ["job_id"], name: "index_rails_pulse_job_runs_on_job_id"
    t.index ["occurred_at"], name: "index_rails_pulse_job_runs_on_occurred_at"
    t.index ["run_id"], name: "index_rails_pulse_job_runs_on_run_id", unique: true
    t.index ["status"], name: "index_rails_pulse_job_runs_on_status"
  end

  create_table "rails_pulse_jobs", force: :cascade do |t|
    t.string "name", null: false, comment: "Job class name"
    t.string "queue_name", comment: "Default queue"
    t.text "description", comment: "Optional description"
    t.integer "runs_count", default: 0, null: false, comment: "Cache of total runs"
    t.integer "failures_count", default: 0, null: false, comment: "Cache of failed runs"
    t.integer "retries_count", default: 0, null: false, comment: "Cache of retried runs"
    t.decimal "avg_duration", precision: 15, scale: 6, comment: "Average duration in milliseconds"
    t.text "tags", comment: "JSON array of tags"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "p95_duration", precision: 15, scale: 6, comment: "95th percentile duration in milliseconds"
    t.decimal "p99_duration", precision: 15, scale: 6, comment: "99th percentile duration in milliseconds"
    t.index ["name"], name: "index_rails_pulse_jobs_on_name", unique: true
    t.index ["queue_name"], name: "index_rails_pulse_jobs_on_queue"
    t.index ["runs_count"], name: "index_rails_pulse_jobs_on_runs_count"
  end

  create_table "rails_pulse_operations", force: :cascade do |t|
    t.bigint "request_id", comment: "Link to the request"
    t.bigint "job_run_id", comment: "Link to a background job execution"
    t.bigint "query_id", comment: "Link to the normalized SQL query"
    t.string "operation_type", null: false, comment: "Type of operation (e.g., database, view, gem_call)"
    t.string "label", null: false, comment: "Descriptive name (e.g., SELECT FROM users WHERE id = 1, render layout)"
    t.decimal "duration", precision: 15, scale: 6, null: false, comment: "Operation duration in milliseconds"
    t.string "codebase_location", comment: "File and line number (e.g., app/models/user.rb:25)"
    t.float "start_time", default: 0.0, null: false, comment: "Operation start time in milliseconds"
    t.datetime "occurred_at", precision: nil, null: false, comment: "When the request started"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "row_count"
    t.boolean "cache_hit", default: false, null: false
    t.text "repeated_query_group"
    t.integer "repetition_count"
    t.index ["created_at", "query_id"], name: "idx_operations_for_aggregation"
    t.index ["job_run_id"], name: "index_rails_pulse_operations_on_job_run_id"
    t.index ["occurred_at", "duration", "operation_type"], name: "index_rails_pulse_operations_on_time_duration_type"
    t.index ["operation_type"], name: "index_rails_pulse_operations_on_operation_type"
    t.index ["query_id", "duration", "occurred_at"], name: "index_rails_pulse_operations_query_performance"
    t.index ["query_id", "occurred_at"], name: "index_rails_pulse_operations_on_query_and_time"
    t.index ["request_id"], name: "index_rails_pulse_operations_on_request_id"
    t.check_constraint "request_id IS NOT NULL OR job_run_id IS NOT NULL", name: "rails_pulse_operations_request_or_job_run"
  end

  create_table "rails_pulse_queries", force: :cascade do |t|
    t.string "hashed_sql", limit: 32, null: false, comment: "MD5 hash of normalized SQL for indexing"
    t.text "normalized_sql", null: false, comment: "Normalized SQL query string (e.g., SELECT * FROM users WHERE id = ?)"
    t.datetime "analyzed_at", comment: "When query analysis was last performed"
    t.text "explain_plan", comment: "EXPLAIN output from actual SQL execution"
    t.text "issues", comment: "JSON array of detected performance issues"
    t.text "metadata", comment: "JSON object containing query complexity metrics"
    t.text "query_stats", comment: "JSON object with query characteristics analysis"
    t.text "backtrace_analysis", comment: "JSON object with call chain and N+1 detection"
    t.text "index_recommendations", comment: "JSON array of database index recommendations"
    t.text "n_plus_one_analysis", comment: "JSON object with enhanced N+1 query detection results"
    t.text "suggestions", comment: "JSON array of optimization recommendations"
    t.text "tags", comment: "JSON array of tags for filtering and categorization"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["hashed_sql"], name: "index_rails_pulse_queries_on_hashed_sql", unique: true
  end

  create_table "rails_pulse_requests", force: :cascade do |t|
    t.bigint "route_id", null: false, comment: "Link to the route"
    t.decimal "duration", precision: 15, scale: 6, null: false, comment: "Total request duration in milliseconds"
    t.integer "status", null: false, comment: "HTTP status code (e.g., 200, 500)"
    t.boolean "is_error", default: false, null: false, comment: "True if status >= 500"
    t.string "request_uuid", null: false, comment: "Unique identifier for the request (e.g., UUID)"
    t.string "controller_action", comment: "Controller and action handling the request (e.g., PostsController#show)"
    t.datetime "occurred_at", precision: nil, null: false, comment: "When the request started"
    t.text "tags", comment: "JSON array of tags for filtering and categorization"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "response_size_bytes"
    t.index ["created_at", "route_id"], name: "idx_requests_for_aggregation"
    t.index ["occurred_at"], name: "index_rails_pulse_requests_on_occurred_at"
    t.index ["request_uuid"], name: "index_rails_pulse_requests_on_request_uuid", unique: true
    t.index ["route_id", "occurred_at"], name: "index_rails_pulse_requests_on_route_id_and_occurred_at"
    t.index ["route_id"], name: "index_rails_pulse_requests_on_route_id"
  end

  create_table "rails_pulse_routes", force: :cascade do |t|
    t.string "method", null: false, comment: "HTTP method (e.g., GET, POST)"
    t.string "path", null: false, comment: "Request path (e.g., /posts/index)"
    t.text "tags", comment: "JSON array of tags for filtering and categorization"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["method", "path"], name: "index_rails_pulse_routes_on_method_and_path", unique: true
    t.index ["path"], name: "index_rails_pulse_routes_on_path"
  end

  create_table "rails_pulse_summaries", force: :cascade do |t|
    t.datetime "period_start", null: false, comment: "Start of the aggregation period"
    t.datetime "period_end", null: false, comment: "End of the aggregation period"
    t.string "period_type", null: false, comment: "Aggregation period type: hour, day, week, month"
    t.string "summarizable_type", null: false
    t.bigint "summarizable_id", null: false, comment: "Link to Route or Query"
    t.integer "count", default: 0, null: false, comment: "Total number of requests/operations"
    t.float "avg_duration", comment: "Average duration in milliseconds"
    t.float "min_duration", comment: "Minimum duration in milliseconds"
    t.float "max_duration", comment: "Maximum duration in milliseconds"
    t.float "p50_duration", comment: "50th percentile duration"
    t.float "p95_duration", comment: "95th percentile duration"
    t.float "p99_duration", comment: "99th percentile duration"
    t.float "total_duration", comment: "Total duration in milliseconds"
    t.float "stddev_duration", comment: "Standard deviation of duration"
    t.integer "error_count", default: 0, comment: "Number of error responses (5xx)"
    t.integer "success_count", default: 0, comment: "Number of successful responses"
    t.integer "status_2xx", default: 0, comment: "Number of 2xx responses"
    t.integer "status_3xx", default: 0, comment: "Number of 3xx responses"
    t.integer "status_4xx", default: 0, comment: "Number of 4xx responses"
    t.integer "status_5xx", default: 0, comment: "Number of 5xx responses"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_rails_pulse_summaries_on_created_at"
    t.index ["period_start"], name: "index_rails_pulse_summaries_on_period_start"
    t.index ["period_type", "period_start"], name: "index_rails_pulse_summaries_on_period"
    t.index ["summarizable_id"], name: "index_rails_pulse_summaries_on_summarizable_id"
    t.index ["summarizable_type", "summarizable_id", "period_type", "period_start"], name: "idx_pulse_summaries_unique", unique: true
  end

  create_table "revocation_of_authorizations", force: :cascade do |t|
    t.bigint "authorization_request_id", null: false
    t.datetime "created_at", null: false
    t.string "reason", null: false
    t.datetime "updated_at", null: false
    t.bigint "authorization_id"
    t.index ["authorization_id"], name: "index_revocation_of_authorizations_on_authorization_id"
    t.index ["authorization_request_id"], name: "index_revocation_of_authorizations_on_authorization_request_id"
  end

  create_table "settings", force: :cascade do |t|
    t.string "key", null: false
    t.text "value"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_settings_on_key", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "current_organization_id"
    t.string "email", null: false
    t.boolean "email_verified", default: false
    t.string "external_id"
    t.string "family_name"
    t.string "given_name"
    t.string "job_title"
    t.string "phone_number"
    t.boolean "phone_number_verified", default: false
    t.string "roles", default: [], array: true
    t.jsonb "settings", default: {}
    t.datetime "updated_at", null: false
    t.datetime "banned_at"
    t.text "ban_reason"
    t.index ["current_organization_id"], name: "index_users_on_current_organization_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["external_id"], name: "index_users_on_external_id", unique: true, where: "(external_id IS NOT NULL)"
    t.index ["settings"], name: "index_users_on_settings", using: :gin
    t.check_constraint "banned_at IS NULL OR ban_reason IS NOT NULL AND ban_reason <> ''::text", name: "ban_reason_required_when_banned"
  end

  create_table "verified_emails", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "status", default: "unknown", null: false
    t.datetime "updated_at", null: false
    t.datetime "verified_at"
    t.index ["email"], name: "index_verified_emails_on_email", unique: true
  end

  create_table "versions", force: :cascade do |t|
    t.string "whodunnit"
    t.datetime "created_at"
    t.bigint "item_id", null: false
    t.string "item_type", null: false
    t.string "event", null: false
    t.jsonb "object"
    t.jsonb "object_changes"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  create_table "wallet_registry_executive_certifications", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "organization_id", null: false
    t.string "siren", null: false
    t.string "siret", null: false
    t.string "sub", null: false
    t.string "acr", null: false
    t.string "amr", default: [], null: false, array: true
    t.string "pro_connect_session_id", null: false
    t.string "identity_provider_id"
    t.datetime "authenticated_at"
    t.datetime "certified_at", null: false
    t.string "retention_policy", default: "registre_wallet", null: false
    t.date "keep_until"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "idx_wallet_executive_certifications_organization"
    t.index ["user_id", "organization_id", "pro_connect_session_id"], name: "idx_wallet_executive_certifications_session", unique: true
  end

  create_table "wallet_registry_identity_checks", force: :cascade do |t|
    t.bigint "authorization_request_id", null: false
    t.bigint "user_id", null: false
    t.string "point", null: false
    t.string "result", null: false
    t.string "fingerprint", null: false
    t.text "reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["authorization_request_id", "point", "created_at"], name: "index_wallet_registry_identity_checks_latest"
    t.index ["user_id"], name: "index_wallet_registry_identity_checks_on_user_id"
  end

  create_table "wallet_registry_intended_use_claims", force: :cascade do |t|
    t.bigint "intended_use_rulebook_id", null: false
    t.bigint "rulebook_claim_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["intended_use_rulebook_id", "rulebook_claim_id"], name: "index_wallet_registry_intended_use_claims_unicity", unique: true
    t.index ["rulebook_claim_id"], name: "index_wallet_registry_intended_use_claims_on_rulebook_claim_id"
  end

  create_table "wallet_registry_intended_use_rulebooks", force: :cascade do |t|
    t.bigint "intended_use_id", null: false
    t.bigint "rulebook_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["intended_use_id", "rulebook_id"], name: "index_wallet_registry_intended_use_rulebooks_unicity", unique: true
    t.index ["intended_use_id"], name: "idx_on_intended_use_id_2f2127cbf9"
    t.index ["rulebook_id"], name: "index_wallet_registry_intended_use_rulebooks_on_rulebook_id"
  end

  create_table "wallet_registry_intended_uses", force: :cascade do |t|
    t.bigint "authorization_request_id", null: false
    t.string "name"
    t.string "privacy_policy_url"
    t.text "purpose"
    t.date "start_date"
    t.date "end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "identifier", default: -> { "gen_random_uuid()" }, null: false
    t.datetime "revoked_at"
    t.index ["authorization_request_id"], name: "idx_on_authorization_request_id_7fce0ddac2"
    t.index ["identifier"], name: "index_wallet_registry_intended_uses_on_identifier", unique: true
  end

  create_table "wallet_registry_rulebook_claims", force: :cascade do |t|
    t.bigint "rulebook_id", null: false
    t.string "identifier", null: false
    t.string "label", null: false
    t.string "requirement", null: false
    t.string "group_name", null: false
    t.text "description"
    t.integer "position", null: false
    t.string "sd_jwt_path", array: true
    t.string "mdoc_path", array: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["rulebook_id", "identifier"], name: "idx_on_rulebook_id_identifier_0606615909", unique: true
    t.index ["rulebook_id"], name: "index_wallet_registry_rulebook_claims_on_rulebook_id"
  end

  create_table "wallet_registry_rulebooks", force: :cascade do |t|
    t.string "source", null: false
    t.string "identifier", null: false
    t.string "version", null: false
    t.string "name", null: false
    t.string "category"
    t.string "version_label"
    t.string "documentation_url"
    t.string "schema_uri"
    t.string "keywords"
    t.string "format_sd_jwt_vct"
    t.string "format_mdoc_doctype"
    t.jsonb "source_details", default: {}, null: false
    t.boolean "provisional", default: true, null: false
    t.text "provisional_note"
    t.datetime "retired_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source", "identifier", "version"], name: "idx_on_source_identifier_version_904a3bfcc0", unique: true
  end

  create_table "webhook_attempts", force: :cascade do |t|
    t.bigint "webhook_id", null: false
    t.bigint "authorization_request_id", null: false
    t.string "event_name", null: false
    t.integer "status_code"
    t.text "response_body"
    t.jsonb "payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["authorization_request_id"], name: "index_webhook_attempts_on_authorization_request_id"
    t.index ["created_at"], name: "index_webhook_attempts_on_created_at"
    t.index ["event_name"], name: "index_webhook_attempts_on_event_name"
    t.index ["webhook_id", "created_at"], name: "index_webhook_attempts_on_webhook_id_and_created_at", order: { created_at: :desc }
    t.index ["webhook_id"], name: "index_webhook_attempts_on_webhook_id"
  end

  create_table "webhooks", force: :cascade do |t|
    t.string "authorization_definition_id", null: false
    t.string "url", null: false
    t.jsonb "events", default: [], null: false
    t.boolean "enabled", default: false, null: false
    t.boolean "validated", default: false, null: false
    t.text "secret", null: false
    t.datetime "activated_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["authorization_definition_id", "enabled", "validated"], name: "index_webhooks_on_definition_enabled_validated"
    t.index ["authorization_definition_id"], name: "index_webhooks_on_authorization_definition_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "admin_changes", "authorization_requests"
  add_foreign_key "admin_events", "users", column: "admin_id"
  add_foreign_key "api_access_grants", "data_providers"
  add_foreign_key "authorization_documents", "authorizations"
  add_foreign_key "authorization_request_changelogs", "authorization_requests"
  add_foreign_key "authorization_request_events", "authorization_requests"
  add_foreign_key "authorization_request_events", "users"
  add_foreign_key "authorization_request_reopening_cancellations", "authorization_requests", column: "request_id"
  add_foreign_key "authorization_request_reopening_cancellations", "users"
  add_foreign_key "authorization_request_transfers", "authorization_requests"
  add_foreign_key "authorization_requests", "authorization_requests", column: "copied_from_request_id", name: "fk_authorization_requests_copied_from_request", on_delete: :nullify
  add_foreign_key "authorization_requests", "users", column: "applicant_id"
  add_foreign_key "authorizations", "authorization_requests", column: "request_id"
  add_foreign_key "authorizations", "authorizations", column: "parent_authorization_id"
  add_foreign_key "authorizations", "users", column: "applicant_id"
  add_foreign_key "bulk_authorization_request_update_notification_reads", "bulk_authorization_request_updates"
  add_foreign_key "bulk_authorization_request_update_notification_reads", "users"
  add_foreign_key "denial_of_authorizations", "authorization_requests"
  add_foreign_key "form_templates", "habilitation_types"
  add_foreign_key "habilitation_types", "data_providers"
  add_foreign_key "impersonation_actions", "impersonations"
  add_foreign_key "impersonations", "users"
  add_foreign_key "impersonations", "users", column: "admin_id"
  add_foreign_key "instructor_draft_request_documents", "instructor_draft_requests"
  add_foreign_key "instructor_draft_requests", "organizations"
  add_foreign_key "instructor_draft_requests", "users", column: "applicant_id"
  add_foreign_key "instructor_draft_requests", "users", column: "instructor_id"
  add_foreign_key "instructor_modification_requests", "authorization_requests"
  add_foreign_key "messages", "authorization_requests"
  add_foreign_key "messages", "users", column: "from_id"
  add_foreign_key "oauth_access_grants", "oauth_applications", column: "application_id"
  add_foreign_key "oauth_access_grants", "users", column: "resource_owner_id"
  add_foreign_key "oauth_access_tokens", "oauth_applications", column: "application_id"
  add_foreign_key "oauth_access_tokens", "users", column: "resource_owner_id"
  add_foreign_key "rails_pulse_job_runs", "rails_pulse_jobs", column: "job_id"
  add_foreign_key "rails_pulse_operations", "rails_pulse_job_runs", column: "job_run_id"
  add_foreign_key "rails_pulse_operations", "rails_pulse_queries", column: "query_id"
  add_foreign_key "rails_pulse_operations", "rails_pulse_requests", column: "request_id"
  add_foreign_key "rails_pulse_requests", "rails_pulse_routes", column: "route_id"
  add_foreign_key "revocation_of_authorizations", "authorization_requests"
  add_foreign_key "revocation_of_authorizations", "authorizations"
  add_foreign_key "wallet_registry_executive_certifications", "organizations"
  add_foreign_key "wallet_registry_executive_certifications", "users"
  add_foreign_key "wallet_registry_identity_checks", "authorization_requests", on_delete: :cascade
  add_foreign_key "wallet_registry_identity_checks", "users"
  add_foreign_key "wallet_registry_intended_use_claims", "wallet_registry_intended_use_rulebooks", column: "intended_use_rulebook_id", on_delete: :cascade
  add_foreign_key "wallet_registry_intended_use_claims", "wallet_registry_rulebook_claims", column: "rulebook_claim_id"
  add_foreign_key "wallet_registry_intended_use_rulebooks", "wallet_registry_intended_uses", column: "intended_use_id", on_delete: :cascade
  add_foreign_key "wallet_registry_intended_use_rulebooks", "wallet_registry_rulebooks", column: "rulebook_id"
  add_foreign_key "wallet_registry_intended_uses", "authorization_requests", on_delete: :cascade
  add_foreign_key "wallet_registry_rulebook_claims", "wallet_registry_rulebooks", column: "rulebook_id", on_delete: :cascade
  add_foreign_key "webhook_attempts", "authorization_requests"
  add_foreign_key "webhook_attempts", "webhooks"
end
