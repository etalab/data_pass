class Molecules::WalletRegistry::HistoryEventComponent < Atoms::HistoricalAuthorizationRequestEventComponent
  def formatted_created_at_date
    event.created_at.strftime('%d/%m/%Y à %H:%M')
  end

  def external_link?
    false
  end

  def translated_message_summary
    return super unless event.name == 'approve'

    I18n.t('molecules.wallet_registry.history_event_component.approve', **escaped_author_texts).strip
  end
end
