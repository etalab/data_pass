class AuthorizationRequestForms::WalletIntendedUsesController < AuthorizationRequestForms::WalletIntendedUsesStepController
  def create
    act_on_step(AddWalletIntendedUse)
  end

  def destroy
    act_on_step(RemoveWalletIntendedUse, intended_use_id: params.expect(:id))
  end
end
