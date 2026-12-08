module WalletRegistryRequestPage
  TABS = %i[request verification history].freeze

  private

  def prepare_wallet_registry_request_page(authorization_request, selected_tab:, failed_identity_check: nil)
    @authorization_request = authorization_request.decorate
    @events = wallet_registry_request_events(authorization_request)
    @verification = WalletRegistry::IdentityVerification.new(authorization_request)
    @failed_identity_check = failed_identity_check
    @tabs = TABS
    @selected_tab = TABS.find { |tab| tab.to_s == selected_tab.to_s } || TABS.first
  end

  def wallet_registry_request_events(authorization_request)
    authorization_request.events.includes(%i[authorization_request user entity]).reorder(created_at: :desc)
  end
end
