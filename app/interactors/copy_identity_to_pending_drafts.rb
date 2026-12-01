class CopyIdentityToPendingDrafts < ApplicationInteractor
  def call
    pending_drafts.find_each(&:copy_loaded_identity!)
  end

  private

  def pending_drafts
    context.organization.authorization_requests
      .drafts
      .where("data -> 'identity_source' = ?", IdentitySources::Sirene::PENDING)
  end
end
