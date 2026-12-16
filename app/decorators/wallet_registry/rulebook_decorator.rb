class WalletRegistry::RulebookDecorator < ApplicationDecorator
  delegate_all

  def technical_line
    [
      t('wallet_registry.rulebook.category', category: category || t('wallet_registry.rulebook.category_unknown')),
      version_label,
      t('wallet_registry.rulebook.formats', count: formats.size, formats: format_labels.join(', '))
    ].join(' · ')
  end
end
