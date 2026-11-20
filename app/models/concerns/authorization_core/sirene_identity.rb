module AuthorizationCore::SireneIdentity
  extend ActiveSupport::Concern

  included do
    store_accessor :data, *IdentitySources::Sirene::ATTRIBUTE_NAMES.map { |attribute| :"identity_#{attribute}" }, :identity_retrieved_at
  end

  def copy_identity_from_sirene
    return if organization.nil?

    self.data = data.merge(
      IdentitySources::Sirene.new.attributes(organization).transform_keys { |attribute| "identity_#{attribute}" },
      'identity_retrieved_at' => Time.zone.now.iso8601
    )
  end

  def identity_retrieved?
    identity_retrieved_at.present? && IdentitySources::Sirene::RETRIEVED.include?(identity_source)
  end

  def identity_pending?
    identity_source == IdentitySources::Sirene::PENDING
  end

  def mark_identity_unavailable
    return if identity_retrieved?

    self.identity_source = IdentitySources::Sirene::UNAVAILABLE
  end
end
