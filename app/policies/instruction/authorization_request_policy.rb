class Instruction::AuthorizationRequestPolicy < ApplicationPolicy
  def show?
    reporter_for_record?
  end

  def refuse?
    show? &&
      decision_maker_for_record? &&
      record.can_refuse?
  end

  def revoke?
    show? &&
      instructor_for_record? &&
      record.can_revoke?
  end

  def request_changes?
    show? &&
      decision_maker_for_record? &&
      record.can_request_changes?
  end

  def approve?
    show? &&
      decision_maker_for_record? &&
      !record.definition.wallet_registry? &&
      record.can_approve?
  end

  def archive?
    show? &&
      instructor_for_record? &&
      record.can_archive?
  end

  def messages?
    feature_enabled?(:messaging) &&
      show?
  end

  def send_message?
    messages? &&
      instructor_for_record?
  end

  def cancel_reopening?
    feature_enabled?(:reopening) &&
      show? &&
      instructor_for_record? &&
      record.can_cancel_reopening?
  end

  def cancel_next_stage?
    show? &&
      instructor_for_record? &&
      record.can_cancel_next_stage?
  end

  def transfer?
    show? &&
      instructor_for_record? &&
      record.persisted? &&
      record.transferable? &&
      (record.reopening? || record.state != 'draft')
  end

  def moderate?
    archive? ||
      approve? ||
      refuse? ||
      revoke? ||
      request_changes? ||
      cancel_reopening? ||
      cancel_next_stage?
  end

  private

  def decision_maker_for_record?
    return user.verifier? if record.definition.wallet_registry?

    instructor_for_record?
  end

  def instructor_for_record?
    user.instructor?(authorization_request_type)
  end

  def reporter_for_record?
    user.reporter?(authorization_request_type)
  end

  def authorization_request_type
    record.type.underscore.split('/').last
  end

  def feature_enabled?(name)
    record.definition.feature?(name)
  end

  class Scope < Scope
    def resolve
      scope.where(type: user.authorization_request_types_for(:reporter))
    end
  end
end
