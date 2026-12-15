class BuildWalletIntendedUse < ApplicationInteractor
  def call
    context.opened_use = context.authorization_request.wallet_intended_uses.build
    context.focus = 'name'
  end
end
