class RecordWalletIdentityCheck < ApplicationOrganizer
  around do |organizer|
    context.authorization_request.with_lock { organizer.call }
  end

  organize CreateWalletIdentityCheckModel
end
