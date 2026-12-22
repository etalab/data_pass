class DashboardController < AuthenticatedUserController
  include SubdomainsHelper

  Tab = Data.define(:id, :path)

  def index
    return redirect_to(verification_wallet_registry_path) if current_user.verifier?

    redirect_to dashboard_show_path(id: default_tab)
  end

  def show
    @tabs = build_tabs
    @facade = build_facade
  end

  private

  def build_facade
    case params[:id]
    when 'demandes'
      build_facade_for(DashboardDemandesFacade, AuthorizationRequest)
    when 'habilitations'
      build_facade_for(DashboardHabilitationsFacade, Habilitation)
    when 'enregistrements'
      build_facade_for(DashboardEnregistrementsFacade, WalletRegistration)
    else
      redirect_to(dashboard_show_path(id: 'demandes'))
    end
  end

  def build_facade_for(facade_class, scoped_model)
    facade_class.new(
      user: current_user,
      search_query: params[:search_query],
      subdomain_types: current_subdomain_types,
      scoped_relation: scoped_relation_for(scoped_model)
    )
  end

  def scoped_relation_for(scoped_model)
    return policy_scope(scoped_model) if scoped_model == AuthorizationRequest

    policy_scope(Authorization).where(type: scoped_model.name)
  end

  def build_tabs
    tab_ids = %w[demandes habilitations]
    tab_ids << 'enregistrements' if params[:id] == 'enregistrements' || registrations?

    tab_ids.map { |id| Tab.new(id, dashboard_show_path(id:)) }
  end

  def registrations?
    @registrations = build_unfiltered_facade(DashboardEnregistrementsFacade, WalletRegistration).any? if @registrations.nil?
    @registrations
  end

  def query_parameters
    request.query_parameters
  end

  def current_subdomain_types
    return unless registered_subdomain?

    registered_subdomain.authorization_request_types
  end

  def default_tab
    demandes_facade = build_unfiltered_facade(DashboardDemandesFacade, AuthorizationRequest)
    return 'demandes' if demandes_facade.any?

    habilitations_facade = build_unfiltered_facade(DashboardHabilitationsFacade, Habilitation)
    return 'habilitations' if habilitations_facade.any?

    registrations? ? 'enregistrements' : 'demandes'
  end

  def build_unfiltered_facade(facade_class, scoped_model)
    facade_class.new(
      user: current_user,
      search_query: nil,
      subdomain_types: current_subdomain_types,
      scoped_relation: scoped_relation_for(scoped_model)
    )
  end
end
