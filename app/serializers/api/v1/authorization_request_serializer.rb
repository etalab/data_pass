class API::V1::AuthorizationRequestSerializer < ActiveModel::Serializer
  attributes :id,
    :public_id,
    :definition_id,
    :type,
    :state,
    :form_uid,
    :data,
    :created_at,
    :last_submitted_at,
    :last_validated_at,
    :reopening,
    :reopened_at,
    :metadata

  attribute :meta, if: -> { warnings.present? }

  has_many :authorizations, serializer: API::V1::AuthorizationSerializer, key: :habilitations
  has_one :organization, serializer: API::V1::OrganizationSerializer, key: :organisation
  has_one :applicant, serializer: API::V1::UserSerializer, key: :applicant
  has_one :service_provider, serializer: API::V1::ServiceProviderSerializer
  has_many :events_without_bulk_update, serializer: API::V1::AuthorizationRequestEventSerializer, key: :events

  def data
    object.respond_to?(:identity_data) ? object.data.merge(object.identity_data) : object.data
  end

  def reopening
    object.reopening?
  end

  def meta
    { warnings: }
  end

  def warnings
    instance_options[:warnings]
  end

  def metadata
    object.metadata_for(:api)
  end

  def definition_id
    object.definition.id
  end
end
