class Molecules::WalletRegistry::IntendedUsesSummaryComponent < ApplicationComponent
  include Molecules::WalletRegistry::IntendedUsesHelpers

  def initialize(authorization_request:, uses:)
    @authorization_request = authorization_request
    @uses = uses
  end

  private

  attr_reader :authorization_request, :uses

  def use_title(use)
    use.name.presence || wallet_intended_uses_t('summary.unnamed')
  end

  def purpose(use)
    use.purpose.presence || wallet_intended_uses_t('summary.not_filled')
  end

  def privacy_policy(use)
    use.own_privacy_policy_url || wallet_intended_uses_t('summary.privacy_policy_inherited')
  end

  def period(use)
    return wallet_intended_uses_t('summary.period_missing') if use.start_date.blank?

    start = l(use.start_date)
    return wallet_intended_uses_t('summary.period_open', start:) if use.end_date.blank?

    wallet_intended_uses_t('summary.period_from_to', start:, end: l(use.end_date))
  end
end
