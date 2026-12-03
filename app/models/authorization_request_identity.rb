class AuthorizationRequestIdentity
  def initialize(authorization_request)
    @authorization_request = authorization_request
  end

  def copy_from_organization
    return if organization.nil?

    authorization_request.data = authorization_request.data.merge(
      IdentitySources::Sirene.new.attributes(organization).transform_keys { |attribute| "identity_#{attribute}" },
      'identity_retrieved_at' => Time.zone.now.iso8601
    )
  end

  def mark_unavailable
    return if authorization_request.identity_retrieved?

    authorization_request.identity_state = IdentitySources::Sirene::UNAVAILABLE
  end

  private

  attr_reader :authorization_request

  delegate :organization, to: :authorization_request
end
