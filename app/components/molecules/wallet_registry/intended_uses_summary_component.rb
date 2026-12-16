class Molecules::WalletRegistry::IntendedUsesSummaryComponent < ApplicationComponent
  def initialize(authorization_request:, uses:)
    @authorization_request = authorization_request
    @uses = uses
  end

  private

  attr_reader :authorization_request, :uses

  def use_title(use)
    use.name.presence || t('.unnamed')
  end

  def purpose(use)
    use.purpose.presence || t('.not_filled')
  end

  def privacy_policy(use)
    use.own_privacy_policy_url || t('.privacy_policy_inherited')
  end

  def period(use)
    return t('.period_missing') if use.start_date.blank?

    start = l(use.start_date)
    return t('.period_open', start:) if use.end_date.blank?

    t('.period_from_to', start:, end: l(use.end_date))
  end
end
