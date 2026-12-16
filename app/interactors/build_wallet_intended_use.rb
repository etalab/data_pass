class BuildWalletIntendedUse < ApplicationInteractor
  def call
    return refuse_one_more_use if full?

    context.opened_use = untouched_last_use || authorization_request.wallet_intended_uses.build
    context.focus = 'name'
  end

  private

  def full?
    untouched_last_use.nil? && authorization_request.active_wallet_intended_uses.size >= WalletRegistry::IntendedUse::MAX_PER_AUTHORIZATION_REQUEST
  end

  def refuse_one_more_use
    context.error_title = I18n.t('authorization_request_forms.wallet_intended_uses.too_many.title', count: WalletRegistry::IntendedUse::MAX_PER_AUTHORIZATION_REQUEST)
  end

  def untouched_last_use
    last_use = authorization_request.active_wallet_intended_uses.last
    last_use if last_use&.untouched?
  end

  def authorization_request
    context.authorization_request
  end
end
