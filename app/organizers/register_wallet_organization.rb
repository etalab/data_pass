class RegisterWalletOrganization < ApplicationOrganizer
  before do
    context.state_machine_event = :approve
    context.event_entity = :authorization
  end

  around do |organizer|
    context.authorization_request.with_lock { organizer.call }
  end

  organize CheckWalletOrganizationRegistrable,
    CreateAuthorization,
    ExecuteAuthorizationRequestTransitionWithCallbacks
end
