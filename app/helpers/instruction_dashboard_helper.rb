module InstructionDashboardHelper
  def instruction_dashboard_tabs
    InstructionDashboardTabs.new(current_user).tabs
  end

  def instruction_dashboard_title
    return t('instruction.dashboard.show.title_with_registry') if instruction_and_registry_dashboard?
    return t('instruction.dashboard.show.title') unless current_user.verifier?

    t('instruction.dashboard.show.registry_only_title')
  end

  def instruction_and_registry_dashboard?
    current_user.verifier? && current_user.reporter?
  end

  def own_authorization_requests_link?
    !current_user.verifier? || current_user.authorization_requests_as_applicant.exists?
  end

  def own_authorization_requests_path
    current_user.verifier? ? dashboard_show_path(id: 'demandes') : dashboard_path
  end
end
