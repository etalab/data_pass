module WalletRegistrationRedirection
  private

  def redirect_to_wallet_registration(authorization)
    return false unless authorization.is_a?(WalletRegistration)

    redirect_to wallet_registration_path(authorization)
    true
  end
end
