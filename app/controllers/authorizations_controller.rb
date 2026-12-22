class AuthorizationsController < AuthenticatedUserController
  include WalletRegistrationRedirection

  helper DemandesHabilitations::CommonHelper

  before_action :set_context, only: :index
  before_action :set_authorization, only: :show
  before_action :redirect_to_canonical, only: :show
  decorates_assigned :authorization, :authorizations, :authorization_request

  def index
    authorize authorization_or_request, :authorizations?
    return if redirect_to_wallet_registration(@authorization || @authorization_request.latest_authorization)

    @authorizations = @authorization_request
      .authorizations
      .includes(:approving_instructor)
      .order(created_at: :desc)
  end

  def show
    authorize @authorization, :show?
    return if redirect_to_wallet_registration(@authorization)

    @authorization_as_request_validated = @authorization.request_as_validated.decorate
  end

  private

  def set_context
    if params[:authorization_id].present?
      @authorization = Authorization.find(params.expect(:authorization_id))
      @authorization_request = @authorization.request
    else
      @authorization_request = AuthorizationRequest.find(params.expect(:authorization_request_id))
    end
  end

  def set_authorization
    @authorization = Authorization.find(params.expect(:id))
  end

  def redirect_to_canonical
    return unless params[:id] == @authorization.slug.to_s

    redirect_to authorization_path(@authorization), status: :moved_permanently
  end

  def authorization_or_request
    @authorization || @authorization_request
  end

  def layout_name
    return 'authorization_with_tabs' if @authorization.present?

    'authorization_request_with_tabs'
  end
end
