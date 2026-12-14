class Molecules::WalletRegistry::DelayComponent < ApplicationComponent
  BADGE_STATUSES = { warning: :warning, overdue: :error }.freeze

  def initialize(deadline:)
    @deadline = deadline
    super()
  end

  def call
    return label if badge_status.nil?

    render(DsfrComponent::BadgeComponent.new(status: badge_status, size: :sm)) { label }
  end

  private

  attr_reader :deadline

  def badge_status
    BADGE_STATUSES[deadline.status]
  end

  def label
    return t('wallet_registry_verification.delay.overdue', count: deadline.remaining_days.abs) if deadline.status == :overdue
    return t('wallet_registry_verification.delay.last_day') if deadline.remaining_days.zero?

    t('wallet_registry_verification.delay.remaining', count: deadline.remaining_days)
  end
end
