class Organisms::WalletRegistry::SignInComponent < ApplicationComponent
  ANSWERS = %w[dirigeant agent].freeze

  VERIFICATION_FAILURE_REFUSALS = {
    'acr_not_dirigeant' => :executive_not_certified,
    'proconnect_error' => :executive_not_certified,
    'siret_outside_siren' => :executive_siret_outside_siren,
    'identity_mismatch' => :executive_identity_mismatch,
    'organization_without_siren' => :executive_organization_without_siren
  }.freeze

  EXECUTIVE_CERTIFICATION_VIOLATIONS = %i[executive_certification_required executive_certified_for_another_organization].freeze

  def initialize(answer:, violation:, verification:, eligibility:, signed_in:)
    @answer = answer.presence_in(ANSWERS)
    @violation = violation
    @verification = verification
    @eligibility = eligibility
    @signed_in = signed_in
  end

  def before_render
    @refusal = verification_failure_refusal || (access_refusal if signed_in?)
  end

  private

  attr_reader :answer, :violation, :verification, :eligibility, :refusal

  delegate :organization, :certified_organization, to: :eligibility, allow_nil: true

  def answer_text
    return t('.answers.dirigeant_without_certification') if answer == 'dirigeant' && !executive_journey_open?

    t(".answers.#{answer}")
  end

  def refusal_alert_class
    refusal == :executive_not_confirmed_yet ? 'fr-alert--info' : 'fr-alert--error'
  end

  def refusal_title
    t(".refusals.#{refusal}.title", default: t('.refusals.default.title'), organization_name: organization&.name)
  end

  def refusal_description
    t(".refusals.#{refusal}.description", default: t('.refusals.default.description'), organization_name: organization&.name, certified_organization_name: certified_organization&.name, support_email: definition.support_email)
  end

  def pro_connect_button?
    refusal != :public_organization_answered_as_executive
  end

  def pro_connect_locals
    locals = { return_to: return_path, title: nil, wrapper_class: nil, identity_check_notice: false }

    return locals unless executive_sign_in?
    return locals.merge(hidden_fields: { parcours: 'dirigeant' }) unless signed_in?

    locals.merge(identity_federator: 'proconnect_dirigeant', hidden_fields: { siret_hint: organization&.siret })
  end

  def return_path
    new_authorization_request_path(definition_id: definition.id, eligibility_confirmed: (true unless signed_in?), parcours: answer)
  end

  def change_answer_path
    new_authorization_request_path(definition_id: definition.id, changer_de_reponse: (true if signed_in?))
  end

  def definition
    @definition ||= AuthorizationDefinition.find('registre_wallet')
  end

  def signed_in?
    @signed_in
  end

  def verification_failure_refusal
    return unless verification&.dig('status') == 'failure'

    VERIFICATION_FAILURE_REFUSALS.fetch(verification['reason'], :default)
  end

  def access_refusal
    return :executive_certification_unavailable if executive_certification_violation? && !executive_journey_open?
    return :executive_not_confirmed_yet if answer == 'dirigeant' && violation == :executive_certification_required
    return :organization_check_pending if violation == :organization_closed && organization.insee_refresh_due?

    violation
  end

  def executive_sign_in?
    executive_journey_open? && (answer == 'dirigeant' || executive_certification_violation?)
  end

  def executive_certification_violation?
    EXECUTIVE_CERTIFICATION_VIOLATIONS.include?(violation)
  end

  def executive_journey_open?
    FeatureFlag.enabled?(:proconnect_dirigeant)
  end
end
