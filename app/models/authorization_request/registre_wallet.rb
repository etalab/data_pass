class AuthorizationRequest::RegistreWallet < AuthorizationRequest
  include AuthorizationExtensions::Wallet::Organization
  include AuthorizationExtensions::WalletService
end
