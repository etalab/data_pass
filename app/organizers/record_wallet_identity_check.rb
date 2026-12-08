class RecordWalletIdentityCheck < ApplicationOrganizer
  before do
    context.event_name = 'wallet_identity_check'
    context.event_entity = :wallet_identity_check
  end

  around do |organizer|
    context.authorization_request.with_lock { organizer.call }
  end

  organize CreateWalletIdentityCheckModel,
    CreateAuthorizationRequestEventModel
end
