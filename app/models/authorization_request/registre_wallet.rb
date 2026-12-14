class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::Wallet::Organization
  include AuthorizationExtensions::Wallet::Service
  include AuthorizationExtensions::WalletIntendedUses
  include AuthorizationExtensions::Wallet::Contacts

  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }

  def name
    wallet_service_name.presence || super
  end
end
