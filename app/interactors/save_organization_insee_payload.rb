class SaveOrganizationINSEEPayload < ApplicationInteractor
  def call
    context.organization.update(
      insee_payload: INSEESireneAPIClient.new.etablissement(siret: context.organization.siret),
      last_insee_payload_updated_at: DateTime.current,
      insee_consecutive_failures: 0,
    )
  end
end
