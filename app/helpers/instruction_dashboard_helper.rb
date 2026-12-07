module InstructionDashboardHelper
  def instruction_dashboard_tabs
    InstructionDashboardTabs.new(current_user).tabs
  end

  def instruction_dashboard_title
    return t('instruction.dashboard.show.title') unless current_user.verifier?
    return t('instruction.dashboard.show.title_with_registry') if current_user.reporter?

    t('instruction.dashboard.show.registry_only_title')
  end
end
