class AuthorizationRequestForms::WalletIntendedUseRulebooksController < AuthorizationRequestForms::WalletIntendedUsesStepController
  def index
    @intended_use = @authorization_request.find_wallet_intended_use(params.expect(:intended_use_id))
    @query = params[:q].to_s.strip
    @rulebooks = WalletRegistry::Rulebook.for_catalog.search(@query).to_a
  end

  def create
    act_on_step(AddWalletIntendedUseRulebook, intended_use_id: params.expect(:intended_use_id), rulebook_id: params.expect(:rulebook_id))
  end

  def destroy
    act_on_step(RemoveWalletIntendedUseRulebook, intended_use_id: params.expect(:intended_use_id), rulebook_id: params.expect(:id))
  end

  private

  def layout_name
    'container'
  end
end
