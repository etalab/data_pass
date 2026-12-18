class CompleteWalletExecutiveSubmission < ApplicationOrganizer
  organize CheckWalletPendingRecertification,
    CheckWalletExecutiveRecertification,
    SubmitAuthorizationRequest
end
