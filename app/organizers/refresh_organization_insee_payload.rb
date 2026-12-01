class RefreshOrganizationINSEEPayload < ApplicationOrganizer
  organize SaveOrganizationINSEEPayload,
    CopyIdentityToPendingDrafts
end
