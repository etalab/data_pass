class AssignIdentityToAuthorizationRequest < ApplicationInteractor
  def call
    return unless context.authorization_request.is_a?(AuthorizationExtensions::OrganizationIdentity)

    AuthorizationRequestIdentity.new(context.authorization_request).copy_from_organization
  end
end
