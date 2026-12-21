class Verification::WalletRegistryPolicy < ApplicationPolicy
  def self.decisions_open?
    FeatureFlag.enabled?(:wallet_registry_verifier_decisions)
  end

  def show?
    user.verifier?
  end

  def check_identity?
    user.verifier?
  end

  def register?
    user.verifier? && self.class.decisions_open?
  end
end
