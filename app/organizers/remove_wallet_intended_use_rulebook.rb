class RemoveWalletIntendedUseRulebook < ApplicationOrganizer
  before do
    context.save_context = :save_within_wizard
  end

  organize AssignParamsToAuthorizationRequest,
    RemoveRulebookFromWalletIntendedUse,
    SaveAuthorizationRequest
end
