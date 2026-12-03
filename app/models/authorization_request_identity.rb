class AuthorizationRequestIdentity
  def initialize(authorization_request)
    @authorization_request = authorization_request
  end

  def read_from_organization
    IdentitySources::Sirene.new.attributes(organization)
      .transform_keys { |attribute| "identity_#{attribute}" }
      .merge('identity_retrieved_at' => retrieved_at)
  end

  def copy_from_organization
    return if organization.nil?

    authorization_request.data = authorization_request.data.merge(read_from_organization)
  end

  private

  attr_reader :authorization_request

  delegate :organization, to: :authorization_request

  def retrieved_at
    organization.last_insee_payload_updated_at&.iso8601 if organization.insee_payload.present?
  end
end
