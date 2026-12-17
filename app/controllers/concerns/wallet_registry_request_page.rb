module WalletRegistryRequestPage
  TABS = %i[request verification history].freeze

  private

  def prepare_wallet_registry_request_page(authorization_request, selected_tab:, step:, failed_identity_check: nil)
    @authorization_request = authorization_request.decorate
    @history_entries = WalletRegistry::RequestHistory.new(authorization_request).entries
    @verification = WalletRegistry::RequestVerification.new(authorization_request)
    @registration = authorization_request.authorizations.find_by(type: 'WalletRegistration')
    @failed_identity_check = failed_identity_check
    @steps = WalletRegistry::VerificationSteps.new(step)
    @tabs = TABS
    @selected_tab = TABS.find { |tab| tab.to_s == selected_tab.to_s } || TABS.first
  end
end
