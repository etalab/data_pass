class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::Wallet::Organization
  include AuthorizationExtensions::Wallet::Service
  include AuthorizationExtensions::WalletIntendedUses
  include AuthorizationExtensions::Wallet::Contacts

  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }

  add_checkbox :wallet_registration_policy_accepted
  add_checkbox :wallet_information_certified

  def name
    wallet_service_name.presence || super
  end

  def required_for_step?(step)
    super && step.to_s == current_build_step
  end

  def skip_data_protection_officer_informed_check_box?
    true
  end

  def wallet_incomplete_steps
    steps_with_errors = errors.attribute_names.excluding(:base).map { |attribute| wallet_step_of(attribute) }

    steps_names & steps_with_errors
  end

  private

  def wallet_step_of(attribute)
    case attribute.to_s
    when /\Awallet_service_/ then 'wallet_service'
    when /\Awallet_intended_use/ then 'wallet_intended_uses'
    when /\A(#{AuthorizationExtensions::WalletContacts::CONTACT_TYPES.join('|')})_/ then 'wallet_contacts'
    else 'wallet_organization'
    end
  end
end
