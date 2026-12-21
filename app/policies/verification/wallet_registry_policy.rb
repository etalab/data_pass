class Verification::WalletRegistryPolicy < ApplicationPolicy
  def show?
    user.verifier?
  end

  def check_identity?
    user.verifier?
  end

  def register?
    user.verifier?
  end
end
