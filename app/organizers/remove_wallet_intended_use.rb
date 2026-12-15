class RemoveWalletIntendedUse < ApplicationOrganizer
  before do
    context.save_context = :save_within_wizard
  end

  organize AssignParamsToAuthorizationRequest,
    MarkWalletIntendedUseForDestruction,
    SaveAuthorizationRequest
end
