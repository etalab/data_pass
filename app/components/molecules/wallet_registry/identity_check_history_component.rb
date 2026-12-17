class Molecules::WalletRegistry::IdentityCheckHistoryComponent < ApplicationComponent
  def initialize(identity_check:)
    @identity_check = identity_check
  end

  private

  attr_reader :identity_check

  def summary
    t(
      '.summary_html',
      user_full_name: identity_check.user.full_name,
      point_label:,
      result_label: t(".results.#{identity_check.result}")
    )
  end

  def point_label
    t("molecules.wallet_registry.identity_point_component.labels.#{identity_check.point}")
  end
end
