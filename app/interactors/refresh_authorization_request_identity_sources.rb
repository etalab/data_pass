class RefreshAuthorizationRequestIdentitySources < ApplicationInteractor
  def call
    refreshed = IdentitySources::Sirene.new.refresh(organization)
    organization.reload

    return if refreshed || pending_identity_loaded_meanwhile?

    mark_identity_unavailable
    context.fail!(error: :identity_sources_unavailable)
  end

  private

  def organization
    context.authorization_request.organization
  end

  def pending_identity_loaded_meanwhile?
    context.authorization_request.identity_pending? && organization.insee_payload.present?
  end

  def mark_identity_unavailable
    context.authorization_request.with_lock do
      AuthorizationRequestIdentity.new(context.authorization_request).mark_unavailable
      context.authorization_request.save!(validate: false)
    end
  end
end
