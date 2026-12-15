class WalletRegistry::IntendedUseDecorator < ApplicationDecorator
  delegate_all

  def totals
    return t('wallet_registry.intended_use.totals.none') if rulebooks.empty?

    [
      t('wallet_registry.intended_use.totals.attestations', count: rulebooks.size),
      t('wallet_registry.intended_use.totals.claims', count: claim_count)
    ].join(', ')
  end
end
