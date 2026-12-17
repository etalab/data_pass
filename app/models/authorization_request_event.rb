class AuthorizationRequestEvent < ApplicationRecord
  NAMES = %w[
    approve
    auto_generate
    archive
    create
    refuse
    request_changes
    revoke
    submit
    update
    transfer

    copy
    claim

    executive_certification

    reopen
    cancel_reopening

    applicant_message
    instructor_message

    admin_update
    admin_change
    bulk_update

    start_next_stage
    cancel_next_stage

    system_reminder
    system_archive
    system_import

    create_by_api
    update_by_api
  ].freeze

  belongs_to :user, optional: true
  belongs_to :entity, polymorphic: true
  belongs_to :authorization_request, optional: true

  validates :user, presence: true, unless: -> { name.try(:starts_with?, 'system_') }
  validates :name, inclusion: { in: NAMES }
  validates :retention_policy, inclusion: { in: RetentionPolicy::NAMES }

  before_validation :inherit_retention_policy, on: :create

  validate :entity_type_is_authorized

  delegate :full_name, to: :user, prefix: true, allow_nil: true

  # rubocop:disable-next Metrics/CyclomaticComplexity, Metrics/AbcSize, Metrics/PerceivedComplexity
  def entity_type_is_authorized
    return if name.blank? || entity_type.blank?

    return if name == 'refuse' && entity_type == 'DenialOfAuthorization'
    return if name == 'revoke' && entity_type == 'RevocationOfAuthorization'
    return if name == 'request_changes' && entity_type == 'InstructorModificationRequest'
    return if name == 'transfer' && entity_type == 'AuthorizationRequestTransfer'
    return if name == 'executive_certification' && entity_type == 'WalletRegistry::ExecutiveCertification'
    return if name == 'cancel_reopening' && entity_type == 'AuthorizationRequestReopeningCancellation'
    return if %w[submit admin_update create_by_api update_by_api].include?(name) && entity_type == 'AuthorizationRequestChangelog'
    return if %w[approve auto_generate reopen].include?(name) && entity_type == 'Authorization'
    return if %w[applicant_message instructor_message].include?(name) && entity_type == 'Message'
    return if %w[approve refuse request_changes revoke].exclude?(name) && entity_type == 'AuthorizationRequest'
    return if name == 'admin_change' && entity_type == 'AdminChange'
    return if %w[bulk_update].include?(name) && entity_type == 'BulkAuthorizationRequestUpdate'
    return if name == 'claim' && entity_type == 'InstructorDraftRequest'

    errors.add(:entity_type, :invalid)
  end

  def inherit_retention_policy
    self.retention_policy = authorization_request&.retention_policy || RetentionPolicy::DEFAULT
  end

  def authorization
    entity.authorization
  rescue NoMethodError
    entity
  end
end
