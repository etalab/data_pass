class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::Wallet::Organization
  include AuthorizationExtensions::Wallet::Service
  include AuthorizationExtensions::WalletIntendedUses
  include AuthorizationExtensions::Wallet::Contacts

  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }

  add_checkbox :wallet_registration_policy_accepted
  add_checkbox :wallet_information_certified

  SUBMISSION_ERRORS = {
    official_identity_awaited: %i[base wallet_official_identity_awaited],
    organization_closed: %i[identity_state wallet_organization_closed],
    public_sector_unknown: %i[identity_public_sector wallet_public_sector_unknown],
  }.freeze

  validate :wallet_submission_rules_respected, on: :submit

  def name
    wallet_service_name.presence || super
  end

  def required_for_step?(step)
    super && step.to_s == current_build_step
  end

  def wallet_submission_rules
    WalletRegistry::SubmissionRules.new(self)
  end

  private

  def wallet_submission_rules_respected
    wallet_submission_rules.violations.each do |violation|
      errors.add(*SUBMISSION_ERRORS.fetch(violation))
    end
  end
end
