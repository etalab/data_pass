module AuthorizationExtensions::OrganizationIdentity
  extend ActiveSupport::Concern

  ATTRIBUTES = [*IdentitySources::Sirene::ATTRIBUTE_NAMES.map { |attribute| :"identity_#{attribute}" }, :identity_retrieved_at].freeze

  included do
    store_accessor :data, *ATTRIBUTES

    ATTRIBUTES.each do |attribute|
      define_method(attribute) { identity_read_from_organization? ? identity_from_organization[attribute.to_s] : super() }
    end
  end

  def identity_retrieved?
    identity_retrieved_at.present? && IdentitySources::Sirene::RETRIEVED.include?(identity_state)
  end

  def identity_pending?
    identity_state == IdentitySources::Sirene::PENDING
  end

  def identity_read_from_organization?
    (draft? || changes_requested?) && organization.present?
  end

  def identity_data
    ATTRIBUTES.index_with { |attribute| public_send(attribute) }.compact.stringify_keys
  end

  private

  def identity_from_organization
    AuthorizationRequestIdentity.new(self).read_from_organization
  end
end
