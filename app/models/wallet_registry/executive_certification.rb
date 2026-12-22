class WalletRegistry::ExecutiveCertification < ApplicationRecord
  belongs_to :user
  belongs_to :organization

  has_many :events,
    class_name: 'AuthorizationRequestEvent',
    as: :entity,
    dependent: :restrict_with_exception

  validates :siren, :siret, :sub, :acr, :pro_connect_session_id, :certified_at, presence: true
  validates :retention_policy, inclusion: { in: RetentionPolicy::NAMES }
end
