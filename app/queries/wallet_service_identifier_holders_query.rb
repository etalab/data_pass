class WalletServiceIdentifierHoldersQuery
  STATES_HOLDING_IDENTIFIER = %w[submitted changes_requested validated].freeze

  def initialize(authorization_request)
    @authorization_request = authorization_request
  end

  def perform
    authorization_request.class
      .where(state: STATES_HOLDING_IDENTIFIER)
      .where.not(id: authorization_request.id)
      .where("authorization_requests.data -> 'wallet_service_identifier' = ?", authorization_request.wallet_service_identifier)
      .where(organization_id: organizations_of_the_same_legal_unit)
  end

  private

  attr_reader :authorization_request

  def organizations_of_the_same_legal_unit
    Organization.registered_in_insee_sirene.where('left(legal_entity_id, 9) = ?', siren)
  end

  def siren
    authorization_request.organization.siret&.first(9)
  end
end
