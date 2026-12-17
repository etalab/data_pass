class WalletRegistrationsController < AuthenticatedUserController
  helper AuthorizationRequestsHelpers

  def show
    @registration = WalletRegistration.find(params.expect(:id))
    authorize @registration, :show?, policy_class: WalletRegistrationPolicy

    @authorization_request = @registration.request.decorate
    @snapshot = @registration.request_as_validated.decorate
    @events = history_events if WalletRegistrationPolicy.new(pundit_user, @registration).history?
    @request_path = request_path_for_user
  end

  private

  def request_path_for_user
    authorization_request = @registration.request

    if current_user.verifier?
      verification_wallet_registry_request_path(authorization_request)
    elsif policy(authorization_request).summary?
      summary_authorization_request_form_path(form_uid: authorization_request.form_uid, id: authorization_request.id)
    elsif policy([:instruction, authorization_request]).show?
      instruction_authorization_request_path(authorization_request)
    end
  end

  def history_events
    return WalletRegistry::RequestHistory.new(@registration.request).entries if current_user.verifier?

    events = @registration.request.events
    events.includes(%i[authorization_request user entity]).reorder(created_at: :desc)
  end

  def layout_name
    'application'
  end
end
