module AuthorizationExtensions::OrganizationIdentity
  extend ActiveSupport::Concern

  included do
    store_accessor :data, *IdentitySources::Sirene::ATTRIBUTE_NAMES.map { |attribute| :"identity_#{attribute}" }, :identity_retrieved_at
  end

  def identity_retrieved?
    identity_retrieved_at.present? && IdentitySources::Sirene::RETRIEVED.include?(identity_state)
  end

  def identity_pending?
    identity_state == IdentitySources::Sirene::PENDING
  end
end
