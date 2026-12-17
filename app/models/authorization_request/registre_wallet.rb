class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::Wallet::Organization
  include AuthorizationExtensions::Wallet::Service
  include AuthorizationExtensions::WalletIntendedUses
  include AuthorizationExtensions::Wallet::Contacts

  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }

  def name
    wallet_service_name.presence || super
  end

  def required_for_step?(step)
    super && step.to_s == current_build_step
  end

  def open_to_contacts?
    !draft?
  end

  def previous_step_to_complete
    steps_names.take_while { |step_name| step_name != current_build_step }.find { |step_name| step_incomplete?(step_name) }
  end

  private

  def step_incomplete?(step_name)
    step_being_built = current_build_step
    self.current_build_step = step_name
    invalid?
  ensure
    self.current_build_step = step_being_built
  end
end
