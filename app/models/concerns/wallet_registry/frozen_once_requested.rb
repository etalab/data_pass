module WalletRegistry::FrozenOnceRequested
  extend ActiveSupport::Concern

  included do
    before_create :refuse_addition
    before_update :refuse_frozen_changes
    before_destroy :refuse_deletion
  end

  private

  def refuse_addition
    refuse_change(["ajout d’une #{self.class::FROZEN_SUBJECT}"]) if requested_version?
  end

  def refuse_deletion
    refuse_change(["suppression d’une #{self.class::FROZEN_SUBJECT}"]) if requested_version?
  end

  def refuse_frozen_changes
    frozen_changes = changed_attribute_names_to_save & self.class::FROZEN_ATTRIBUTES
    refuse_change(frozen_changes) if frozen_changes.any? && requested_version?
  end

  def refuse_change(changes)
    raise WalletRegistry::RequestedVersionFrozen.new(rulebook_of_the_version, changes)
  end
end
