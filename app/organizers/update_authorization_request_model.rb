class UpdateAuthorizationRequestModel < ApplicationOrganizer
  organize ProposeWalletServiceIdentifier,
    AssignParamsToAuthorizationRequest,
    AssignFranceConnectDefaults,
    SaveAuthorizationRequest
end
