class WebhookAuthorizationRequestSerializer < ApplicationSerializer
  attributes :id,
    :public_id,
    :type,
    :state,
    :form_uid,
    :data,
    :created_at,
    :last_submitted_at,
    :last_validated_at,
    :metadata

  has_one :organization, serializer: WebhookOrganizationSerializer
  has_one :applicant, serializer: WebhookUserSerializer
  has_one :service_provider, serializer: WebhookServiceProviderSerializer
  has_many :authorizations, serializer: WebhookAuthorizationSerializer

  def metadata
    object.metadata_for(:api)
  end

  def data
    (object.data.keys | identity_keys).index_with { |key|
      begin
        object.public_send(key)
      rescue NoMethodError
        nil
      end
    }.compact.symbolize_keys
  end

  private

  def identity_keys
    object.respond_to?(:identity_data) ? object.identity_data.keys : []
  end
end
