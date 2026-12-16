class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::Wallet::Organization
  include AuthorizationExtensions::Wallet::Service
  include AuthorizationExtensions::WalletIntendedUses

  scope :awaiting_verification, -> { where(state: 'submitted').order(:last_submitted_at) }

  def retention_policy
    'registre_wallet'
  end

  def name
    wallet_service_name.presence || super
  end
end
