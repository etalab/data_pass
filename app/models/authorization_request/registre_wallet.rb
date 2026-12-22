class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::Wallet::Organization
  include AuthorizationExtensions::Wallet::Service
  include AuthorizationExtensions::WalletIntendedUses
  include AuthorizationExtensions::Wallet::Contacts

  has_many :wallet_identity_checks,
    class_name: 'WalletRegistry::IdentityCheck',
    foreign_key: :authorization_request_id,
    inverse_of: :authorization_request,
    dependent: :delete_all

  has_many :decision_events,
    -> { where(name: %w[approve refuse]) },
    class_name: 'AuthorizationRequestEvent',
    foreign_key: :authorization_request_id,
    inverse_of: :authorization_request,
    dependent: nil

  scope :submitted_at_least_once, -> { where.not(last_submitted_at: nil) }
  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }

  scope :processed, lambda {
    where(state: %w[validated refused])
      .left_joins(:decision_events)
      .group(:id)
      .select('authorization_requests.*, MAX(authorization_request_events.created_at) AS decided_at')
      .order(Arel.sql('decided_at DESC NULLS LAST'))
  }

  add_checkbox :wallet_registration_policy_accepted
  add_checkbox :wallet_information_certified

  SUBMISSION_ERRORS = {
    official_identity_awaited: %i[base wallet_official_identity_awaited],
    organization_closed: %i[identity_state wallet_organization_closed],
    public_sector_unknown: %i[identity_public_sector wallet_public_sector_unknown],
    executive_recertification_missing: %i[base wallet_executive_recertification_missing],
  }.freeze

  attr_accessor :wallet_executive_recertification

  validate :wallet_submission_rules_respected, on: :submit

  def retention_policy
    'registre_wallet'
  end

  def name
    wallet_service_name.presence || super
  end

  def read_only_summary?
    !filling?
  end

  def recent_events
    events.includes(%i[authorization_request user entity]).reorder(created_at: :desc)
  end

  def required_for_step?(step)
    super && step.to_s == current_build_step
  end

  def wallet_submission_rules
    WalletRegistry::SubmissionRules.new(self)
  end

  def wallet_website_link
    wallet_website_url if AuthorizationExtensions::Wallet::Organization::HTTPS_URL_FORMAT.match?(wallet_website_url.to_s)
  end

  def incomplete_steps
    submission_errors = errors.dup
    steps_names.select { |step_name| step_incomplete?(step_name) }
  ensure
    errors.copy!(submission_errors)
  end

  def first_incomplete_step_before(step_reached)
    steps_names.take_while { |step_name| step_name != step_reached }.find { |step_name| step_incomplete?(step_name) }
  end

  private

  def step_incomplete?(step_name)
    step_being_built = current_build_step
    self.current_build_step = step_name
    invalid?
  ensure
    self.current_build_step = step_being_built
  end

  def wallet_submission_rules_respected
    wallet_submission_rules.violations.each do |violation|
      errors.add(*SUBMISSION_ERRORS.fetch(violation))
    end
  end
end
