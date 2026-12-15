module AuthorizationExtensions::WalletIntendedUses
  extend ActiveSupport::Concern

  INTENDED_USE_FORM_KEYS = [
    :id, :name, :purpose, :privacy_policy_url, :start_date, :end_date,
    { requested_rulebooks_attributes: [:id, { claim_ids: [] }] }
  ].freeze

  included do
    has_many :wallet_intended_uses,
      -> { order(:id).includes(requested_rulebooks: :requested_claims) },
      class_name: 'WalletRegistry::IntendedUse',
      foreign_key: :authorization_request_id,
      inverse_of: :authorization_request,
      dependent: :destroy,
      validate: false

    accepts_nested_attributes_for :wallet_intended_uses

    extra_nested_attributes[:wallet_intended_uses_attributes] = INTENDED_USE_FORM_KEYS

    def wallet_intended_uses_attributes=(attributes)
      super(WalletRegistry::ExistingNestedAttributes.keep(attributes, wallet_intended_uses))
    end

    with_options if: -> { need_complete_validation?(:wallet_intended_uses) } do
      validate :wallet_intended_use_present
      validate :wallet_intended_uses_valid
    end
  end

  def active_wallet_intended_uses
    wallet_intended_uses.reject(&:marked_for_destruction?)
  end

  def wallet_intended_uses_with_rulebooks
    active_wallet_intended_uses.tap do |uses|
      ActiveRecord::Associations::Preloader.new(records: uses.flat_map(&:active_requested_rulebooks), associations: { rulebook: :claims }).call
    end
  end

  def find_wallet_intended_use(id)
    active_wallet_intended_uses.find { |use| use.id.to_s == id.to_s } || raise(ActiveRecord::RecordNotFound)
  end

  def wallet_registration_certificates_count
    active_wallet_intended_uses.size
  end

  private

  def wallet_intended_use_present
    errors.add(:wallet_intended_uses, :wallet_intended_uses_missing) if active_wallet_intended_uses.empty?
  end

  def wallet_intended_uses_valid
    active_wallet_intended_uses.reject(&:valid?).each do |use|
      use.errors.each { |error| errors.import(error, attribute: :"wallet_intended_uses.#{error.attribute}") }
    end
  end
end
