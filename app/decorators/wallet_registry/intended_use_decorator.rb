class WalletRegistry::IntendedUseDecorator < ApplicationDecorator
  delegate_all

  def totals
    return t('wallet_registry.intended_use.totals.none') if active_requested_rulebooks.empty?

    [
      t('wallet_registry.intended_use.totals.rulebooks', count: active_requested_rulebooks.size),
      t('wallet_registry.intended_use.totals.claims', count: claim_count)
    ].join(', ')
  end

  def path
    routes.authorization_request_form_wallet_intended_use_path(**request_route, id: object.id)
  end

  def rulebooks_path(**)
    routes.authorization_request_form_wallet_intended_use_rulebooks_path(**request_route, intended_use_id: object.id, **)
  end

  def rulebook_path(rulebook_id)
    routes.authorization_request_form_wallet_intended_use_rulebook_path(**request_route, intended_use_id: object.id, id: rulebook_id)
  end

  private

  def routes
    Rails.application.routes.url_helpers
  end

  def request_route
    { form_uid: authorization_request.form_uid, authorization_request_id: object.authorization_request_id }
  end
end
