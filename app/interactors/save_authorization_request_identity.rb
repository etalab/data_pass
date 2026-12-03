class SaveAuthorizationRequestIdentity < ApplicationInteractor
  def call
    context.authorization_request.with_lock do
      AuthorizationRequestIdentity.new(context.authorization_request).copy_from_organization
      context.authorization_request.save!(validate: false)
    end
  end
end
