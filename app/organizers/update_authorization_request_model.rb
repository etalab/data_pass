class UpdateAuthorizationRequestModel < ApplicationOrganizer
  organize ProposeWalletServiceIdentifier,
    UploadWalletServiceNameProof,
    AssignParamsToAuthorizationRequest,
    AssignFranceConnectDefaults,
    SaveAuthorizationRequest
end
