class RefreshAuthorizationRequestIdentitySources < ApplicationInteractor
  def call
    return if IdentitySources::Sirene.new.refresh(context.authorization_request.organization)

    context.fail!(error: :identity_sources_unavailable)
  end
end
