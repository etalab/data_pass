class Verification::WalletRegistryPolicy < ApplicationPolicy
  def show?
    user.verifier?
  end

  def check_identity?
    user.verifier?
  end

  def register?
    user.verifier? && FeatureFlag.enabled?(:wallet_registry_verifier_decisions)
  end
end
