class Molecules::WalletRegistry::IdentityPointStatusComponent < ApplicationComponent
  PARTS = %w[badge result saved saved_message].freeze

  def initialize(point:, part:)
    raise ArgumentError, "unknown part: #{part}" unless PARTS.include?(part.to_s)

    @point = point
    @part = part.to_s
  end

  private

  attr_reader :point, :part

  def dom_id
    "#{Molecules::WalletRegistry::IdentityPointComponent.dom_id(point.key)}-#{part}"
  end

  def check
    point.check
  end

  def badge_class
    "fr-badge fr-badge--sm fr-badge--no-icon fr-badge--#{Molecules::WalletRegistry::IdentityPointComponent::STATE_BADGES.fetch(point.state)}"
  end

  def result_label
    t("molecules.wallet_registry.identity_point_component.states.#{point.state}").downcase
  end

  def author_and_time
    t('molecules.wallet_registry.identity_point_component.checked_by', user_full_name: check.user.full_name, date: l(check.created_at, format: '%d/%m/%Y'), time: saved_time)
  end

  def saved_time
    l(check.created_at, format: '%H:%M')
  end
end
