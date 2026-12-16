class MarkWalletIntendedUseForDestruction < ApplicationInteractor
  def call
    context.authorization_request.find_wallet_intended_use(context.intended_use_id).mark_for_destruction
    context.focus = 'add_use'
  end
end
