class AssignWalletOrganizationIdentifier < ApplicationInteractor
  def call
    return unless authorization_request.is_a?(AuthorizationRequest::RegistreWallet)
    return if authorization_request.wallet_organization_identifier.present?

    authorization_request.wallet_organization_identifier = WalletRegistry::OrganizationIdentifier.for(authorization_request.wallet_siren)
  end

  delegate :authorization_request, to: :context, private: true
end
