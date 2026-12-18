class CreateWalletIdentityCheckModel < ApplicationInteractor
  def call
    context.wallet_identity_check = WalletRegistry::IdentityCheck.new(
      **identity_check_attributes,
      authorization_request: context.authorization_request,
      user: context.user
    )

    context.fail! unless context.wallet_identity_check.save
  end

  def rollback
    context.wallet_identity_check.destroy
  end

  private

  def identity_check_attributes
    context.identity_check_params.to_h.symbolize_keys.slice(:point, :result, :reason, :fingerprint)
  end
end
