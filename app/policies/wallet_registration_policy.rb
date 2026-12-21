class WalletRegistrationPolicy < ApplicationPolicy
  def show?
    user.verifier? || authorization_policy.show?
  end

  def history?
    user.verifier? || authorization_policy.events?
  end

  private

  def authorization_policy
    @authorization_policy ||= AuthorizationPolicy.new(user_context, record)
  end
end
