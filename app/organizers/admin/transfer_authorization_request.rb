class Admin::TransferAuthorizationRequest < ApplicationOrganizer
  organize FindAuthorizationRequest,
    CheckAuthorizationRequestTransferable,
    FindOrganization,
    FindApplicant,
    CheckApplicantBelongsToOrganization,
    TransferAuthorizationRequestToNewOrganization
end
