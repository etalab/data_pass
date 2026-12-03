class RefreshAuthorizationRequestIdentitySources < ApplicationInteractor
  def call
    refreshed = IdentitySources::Sirene.new.refresh(context.authorization_request.organization)
    context.authorization_request.organization.reload

    return if refreshed

    mark_identity_unavailable
    context.fail!(error: :identity_sources_unavailable)
  end

  private

  def mark_identity_unavailable
    context.authorization_request.with_lock do
      AuthorizationRequestIdentity.new(context.authorization_request).mark_unavailable
      context.authorization_request.save!(validate: false)
    end
  end
end
