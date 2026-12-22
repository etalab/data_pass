class SetAuthorizationRequestEventsKeepUntil < ApplicationInteractor
  def call
    RetentionPolicy::PERIODS_AFTER_END.each_key do |policy|
      extend_keep_until(policy, RetentionPolicy.keep_until(policy, context.ended_at))
    end
  end

  private

  def extend_keep_until(policy, keep_until)
    context.authorization_request.events_without_bulk_update
      .where(retention_policy: policy)
      .where('keep_until IS NULL OR keep_until < ?', keep_until)
      .update_all(keep_until:) # rubocop:disable Rails/SkipsModelValidations
  end
end
