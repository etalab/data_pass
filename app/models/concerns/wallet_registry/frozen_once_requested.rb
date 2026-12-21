module WalletRegistry::FrozenOnceRequested
  extend ActiveSupport::Concern

  included do
    before_create :refuse_addition, if: :requested_version?
    before_update :refuse_frozen_changes, if: :requested_version?
    before_destroy :refuse_deletion, if: :requested_version?
  end

  private

  def refuse_addition
    raise WalletRegistry::RequestedVersionFrozen.new(rulebook_of_the_version, [self.class.model_name.human])
  end

  def refuse_deletion
    raise WalletRegistry::RequestedVersionFrozen.new(rulebook_of_the_version, [self.class.model_name.human])
  end

  def refuse_frozen_changes
    frozen_changes = changed_attribute_names_to_save & self.class::FROZEN_ATTRIBUTES
    raise WalletRegistry::RequestedVersionFrozen.new(rulebook_of_the_version, frozen_changes) if frozen_changes.any?
  end
end
