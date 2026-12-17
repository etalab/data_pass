class WalletRegistry::SummaryAlerts
  STEP_PREFIXES = {
    'wallet_service' => /\Awallet_service_/,
    'wallet_intended_uses' => /\Awallet_intended_use/,
    'wallet_contacts' => /\A(#{AuthorizationExtensions::Wallet::Contacts::CONTACT_TYPES.join('|')})_/,
  }.freeze

  ORGANIZATION_REFUSALS = %i[identity_state identity_public_sector].freeze

  attr_reader :refusal

  def initialize(authorization_request, refusal: nil)
    @authorization_request = authorization_request
    @refusal = refusal
  end

  def incomplete_steps
    @incomplete_steps ||= authorization_request.steps_names & errors.attribute_names.excluding(:base).map { |attribute| step_of(attribute) }
  end

  def organization_refusal_messages
    ORGANIZATION_REFUSALS.flat_map { |attribute| errors.messages_for(attribute) }
  end

  def focus
    @focus ||= if errors.added?(:base, :wallet_official_identity_awaited)
                 :identity_awaited
               elsif incomplete_steps.any?
                 :incomplete_steps
               elsif errors.added?(:base, :all_terms_not_accepted)
                 :consents
               elsif refusal
                 :refusal
               end
  end

  def focus?(alert)
    focus == alert
  end

  def first_unchecked_consent
    return unless focus?(:consents)

    authorization_request.required_consents.find { |consent| !ActiveModel::Type::Boolean.new.cast(authorization_request.public_send(consent)) }
  end

  private

  attr_reader :authorization_request

  delegate :errors, to: :authorization_request

  def step_of(attribute)
    STEP_PREFIXES.find { |_step, prefix| attribute.to_s.match?(prefix) }&.first || 'wallet_organization'
  end
end
