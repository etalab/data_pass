class Molecules::WalletRegistry::HistoryEventComponent < Atoms::HistoricalAuthorizationRequestEventComponent
  def formatted_created_at_date
    event.created_at.strftime('%d/%m/%Y à %H:%M')
  end

  def external_link?
    false
  end
end
