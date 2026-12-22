class Molecules::WalletRegistry::HistoryEventComponentPreview < ViewComponent::Preview
  def submission
    render_in_list(first_event_named('submit'))
  end

  def approval_without_link
    render_in_list(first_event_named('approve'))
  end

  private

  def first_event_named(name)
    AuthorizationRequestEvent.where(name:).order(:created_at).first!
  end

  def render_in_list(event)
    render_with_template(
      template: 'molecules/wallet_registry/history_event_component_preview/in_list',
      locals: { event: }
    )
  end
end
