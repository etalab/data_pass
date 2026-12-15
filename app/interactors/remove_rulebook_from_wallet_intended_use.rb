class RemoveRulebookFromWalletIntendedUse < ApplicationInteractor
  def call
    context.opened_use = context.authorization_request.find_wallet_intended_use(context.intended_use_id)
    context.opened_use.remove_rulebook(context.rulebook_id) || raise(ActiveRecord::RecordNotFound)
    context.focus = 'add_attestation'
  end
end
