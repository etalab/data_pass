class Instruction::RevokeAuthorizationsController < InstructionController
  include AuthorizationRequestsFlashes

  before_action :extract_authorization
  before_action :authorize_authorization_revocation

  def new
    @revocation_of_authorization = @authorization.request.revocations.build

    render_new
  end

  def create
    organizer = RevokeAuthorization.call(
      revocation_of_authorization_params:,
      authorization: @authorization,
      user: current_user
    )

    @revocation_of_authorization = organizer.revocation_of_authorization

    if organizer.success?
      success_message_for_authorization_request(
        @authorization.request,
        key: success_message_key
      )

      redirect_to authorization_page_path,
        status: :see_other
    else
      render_new
    end
  end

  private

  def render_new
    return render 'new' unless @authorization.is_a?(WalletRegistration)

    render 'instruction/revoke_wallet_registrations/new', locals: {
      service_name: @authorization.name,
      organization: @authorization.request.organization,
      revocation_url: instruction_authorization_revocation_index_path(@authorization),
    }
  end

  def authorization_page_path
    return wallet_registration_path(@authorization) if @authorization.is_a?(WalletRegistration)

    authorization_path(@authorization)
  end

  def success_message_key
    @authorization.is_a?(WalletRegistration) ? 'instruction.revoke_wallet_registrations.create' : 'instruction.revoke_authorizations.create'
  end

  def extract_authorization
    @authorization = Authorization.find(params.expect(:authorization_id))
  end

  def revocation_of_authorization_params
    params.expect(
      revocation_of_authorization: [:reason],
    )
  end

  def authorize_authorization_revocation
    authorize [:instruction, @authorization], :revoke?
  end

  def model_to_track_for_impersonation
    @authorization
  end
end
