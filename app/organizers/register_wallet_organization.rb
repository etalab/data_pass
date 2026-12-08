class RegisterWalletOrganization < ApplicationOrganizer
  before do
    context.state_machine_event = :approve
    context.event_entity = :authorization
  end

  organize CheckWalletOrganizationRegistrable,
    CreateAuthorization,
    ExecuteAuthorizationRequestTransitionWithCallbacks
end
