class AddRulebookToWalletIntendedUse < ApplicationInteractor
  def call
    context.opened_use = context.authorization_request.find_wallet_intended_use(context.intended_use_id)
    context.opened_use.add_rulebook(rulebook)
    context.focus = "attestation_#{rulebook.id}"
  end

  private

  def rulebook
    @rulebook ||= WalletRegistry::Rulebook.available.find(context.rulebook_id)
  end
end
