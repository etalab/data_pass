class AuthorizationRequestPolicy < ApplicationPolicy # rubocop:disable Metrics/ClassLength
  include CommonAuthorizationModelsPolicies

  def new?
    creation_rules.access_violation.nil?
  end

  def create?
    creation_rules.creation_violation.nil?
  end

  def show?
    same_user_and_organization? &&
      record.draft?
  end

  def summary?
    if same_user_and_organization?
      !record.draft? ||
        record.reopening? ||
        record.valid?(:review)
    elsif same_current_organization? && user.current_organization_verified?
      true
    else
      record.contact_types_for(user).any?
    end
  end

  def update?
    same_user_and_organization? &&
      record.editable_by_applicant?
  end

  def autosave?
    update? &&
      feature_enabled?(:autosave)
  end

  def refresh_identity?
    update? &&
      record.is_a?(AuthorizationExtensions::OrganizationIdentity) &&
      record.identity_read_from_organization?
  end

  def submit?
    same_user_and_organization? &&
      record.persisted? &&
      record.can_submit? &&
      !executive_reconnection_required?
  end

  def submit_as_executive?
    same_user_and_organization? &&
      record.persisted? &&
      record.can_submit? &&
      executive_reconnection_required? &&
      FeatureFlag.enabled?(:proconnect_dirigeant)
  end

  def review?
    record.persisted? &&
      submit?
  end

  def archive?
    record.persisted? &&
      same_user_and_organization? &&
      record.can_archive?
  end

  def reopen?
    record.authorizations.any? do |authorization|
      AuthorizationPolicy.new(user_context, authorization).reopen?
    end
  end

  def cancel_reopening?
    feature_enabled?(:reopening) &&
      !record.dirty_from_v1? &&
      same_user_and_organization? &&
      record.can_cancel_reopening? &&
      !record.submitted?
  end

  def submit_reopening?
    feature_enabled?(:reopening) &&
      same_user_and_organization? &&
      changed_since_latest_approval?
  end

  def messages?
    feature_enabled?(:messaging) &&
      record.persisted? &&
      (same_user_and_organization? || (!record.draft? && full_access_to_tabs?))
  end

  def events?
    same_user_and_organization? || (!record.draft? && full_access_to_tabs?)
  end

  def authorizations?
    same_user_and_organization? || full_access_to_tabs?
  end

  def france_connected_authorizations?
    summary? && record.france_connected_authorizations.exists?
  end

  def send_message?
    messages? && same_user_and_organization?
  end

  def transfer?
    feature_enabled?(:transfer) &&
      !record.dirty_from_v1? &&
      common_transfer?
  end

  def manual_transfer_from_instructor?
    !feature_enabled?(:transfer) &&
      !authorization_definition.wallet_registry? &&
      common_transfer?
  end

  def start_next_stage?
    same_user_and_organization? &&
      record.definition.next_stage? &&
      record.validated?
  end

  def cancel_next_stage?
    same_user_and_organization? &&
      record.definition.previous_stage? &&
      record.filling? &&
      record.can_cancel_next_stage?
  end

  def ongoing_request?
    same_user_and_organization? &&
      record.draft?
  end

  protected

  def full_access_to_tabs?
    same_user_and_organization? ||
      (same_current_organization? && user.current_organization_verified?) ||
      reporter_for_record?
  end

  def common_transfer?
    record.persisted? &&
      same_current_organization? &&
      (record.reopening? || record.state != 'draft' || production_draft?)
  end

  def production_draft?
    record.multi_stage? &&
      record.definition.stage.type == 'production' &&
      record.draft?
  end

  def authorization_definition
    record.definition
  end

  def feature_enabled?(name)
    authorization_definition.feature?(name)
  end

  private

  def executive_reconnection_required?
    record.respond_to?(:wallet_submission_rules) && record.wallet_submission_rules.executive_reconnection_required?
  end

  def creation_rules
    @creation_rules ||= AuthorizationRequestCreationRules.for_request_class(record, organization: current_organization, applicant: user)
  end

  def changed_since_latest_approval?
    ReopeningChangesChecker.new(original_record).changed?
  end

  def original_record
    return record.object if record.decorated?

    record
  end

  def current_user_is_contact?
    record.contact_types_for(user).any?
  end

  def reporter_for_record?
    user.reporter?(record.type.underscore.split('/').last)
  end

  class Scope < Scope
    def resolve
      authorization_requests = scope

      authorization_requests = if user.current_organization_verified?
                                 authorization_requests.where(organization: user.current_organization)
                               else
                                 authorization_requests.where(applicant: user)
                               end

      if registered_subdomain?
        authorization_requests.where(type: registered_subdomain.authorization_request_types)
      else
        authorization_requests
      end
    end
  end
end
