class CheckWalletOrganizationRegistrable < ApplicationInteractor
  def call
    return if WalletRegistry::IdentityVerification.new(context.authorization_request).registrable?

    fail_with_error(:wallet_organization_not_registrable)
  end
end
