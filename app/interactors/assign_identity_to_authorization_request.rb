class AssignIdentityToAuthorizationRequest < ApplicationInteractor
  def call
    return unless context.authorization_request.is_a?(AuthorizationCore::SireneIdentity)

    context.authorization_request.copy_identity_from_sirene
  end
end
