class InstructionDashboardTabs
  Tab = Data.define(:id, :path)

  def initialize(user)
    @user = user
  end

  def tabs
    [*instruction_tabs, *verification_tabs]
  end

  private

  attr_reader :user

  def instruction_tabs
    return [] unless user.reporter?

    %w[demandes habilitations].map { |id| Tab.new(id, url_helpers.instruction_dashboard_show_path(id:)) }
  end

  def verification_tabs
    return [] unless user.verifier?

    [
      Tab.new('demandes-enregistrement', url_helpers.verification_wallet_registry_path),
      Tab.new('enregistrements', url_helpers.verification_processed_wallet_registry_requests_path),
    ]
  end

  def url_helpers
    Rails.application.routes.url_helpers
  end
end
