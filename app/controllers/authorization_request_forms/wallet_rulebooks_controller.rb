class AuthorizationRequestForms::WalletRulebooksController < AuthorizationRequestForms::WalletIntendedUsesController
  before_action :extract_authorization_request

  def index
    authorize @authorization_request, :update?

    @intended_use = @authorization_request.wallet_intended_use(params.expect(:intended_use_id)) || raise(ActiveRecord::RecordNotFound)
    @query = params[:q].to_s.strip
    @rulebooks = WalletRegistry::Rulebook.for_catalog.search(@query).to_a
  end

  private

  def layout_name
    'container'
  end
end
