class Instruction::RevokeAuthorizationRequestsController < Instruction::AbstractAuthorizationRequestsController
  before_action :authorize_authorization_request_revocation

  def new
    @revocation_of_authorization = @authorization_request.revocations.build

    render_new
  end

  def create
    organizer = RevokeAuthorizationRequest.call(revocation_of_authorization_params:, authorization_request: @authorization_request, user: current_user)

    @revocation_of_authorization = organizer.revocation_of_authorization

    if organizer.success?
      success_message_for_authorization_request(@authorization_request, key: success_message_key)

      redirect_to instruction_dashboard_show_path(id: 'demandes'),
        status: :see_other
    else
      render_new
    end
  end

  private

  def render_new
    return render 'new' unless @authorization_request.is_a?(AuthorizationRequest::RegistreWallet)

    render 'instruction/revoke_wallet_registrations/new', locals: {
      service_name: @authorization_request.name,
      organization: @authorization_request.organization,
      revocation_url: instruction_authorization_request_revocation_index_path(@authorization_request),
    }
  end

  def success_message_key
    @authorization_request.is_a?(AuthorizationRequest::RegistreWallet) ? 'instruction.revoke_wallet_registrations.create' : 'instruction.revoke_authorization_requests.create'
  end

  def revocation_of_authorization_params
    params.expect(
      revocation_of_authorization: [:reason],
    )
  end

  def authorize_authorization_request_revocation
    authorize [:instruction, @authorization_request], :revoke?
  end

  def model_to_track_for_impersonation
    @authorization_request
  end
end
