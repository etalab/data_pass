class WalletRegistry::ExecutiveSubmissionsController < AuthenticatedUserController
  helper AuthorizationRequestsHelpers
  helper DemandesHabilitations::CommonHelper
  include AuthorizationRequestSubmissionResponses

  layout 'authorization_request'

  REFUSALS_BY_OUTCOME = {
    'not_executive' => :executive_not_certified,
    'wrong_account' => :executive_identity_mismatch,
    'wrong_organization' => :executive_siret_outside_siren,
    'organization_without_siren' => :executive_organization_without_siren,
  }.freeze

  before_action :extract_authorization_request

  def create
    authorize @authorization_request, :submit_as_executive?

    organizer = StartWalletExecutiveSubmission.call(authorization_request: @authorization_request, authorization_request_params: submission_params, user: current_user)

    if organizer.success?
      session[WalletRegistry::SubmissionIntent::SESSION_KEY] = organizer.submission_intent.to_session

      redirect_to reconnect_wallet_registry_executive_submission_path(form_uid: @authorization_request.form_uid, authorization_request_id: @authorization_request.id), status: :see_other
    else
      render_submit_failure
    end
  end

  def reconnect
    authorize @authorization_request, :submit_as_executive?

    submission_intent = WalletRegistry::SubmissionIntent.from_session(session[WalletRegistry::SubmissionIntent::SESSION_KEY])
    return redirect_to(summary_authorization_request_form_path(form_uid: @authorization_request.form_uid, id: @authorization_request.id)) unless submission_intent&.authorization_request_id == @authorization_request.id

    @return_path = complete_wallet_registry_executive_submission_path(form_uid: @authorization_request.form_uid, authorization_request_id: @authorization_request.id, nonce: submission_intent.nonce)

    render layout: 'container'
  end

  def complete
    authorize @authorization_request, :submit_as_executive?

    organizer = CompleteWalletExecutiveSubmission.call(**completion_context)
    @authorization_request = organizer.authorization_request

    if organizer.success?
      redirect_after_submission
    else
      @wallet_submission_refusal = REFUSALS_BY_OUTCOME.fetch(organizer.submission_intent&.outcome, :resume)
      render_submit_failure
    end
  end

  private

  def completion_context
    {
      authorization_request: @authorization_request,
      user: current_user,
      nonce: params[:nonce],
      submission_intent: WalletRegistry::SubmissionIntent.from_session(session.delete(WalletRegistry::SubmissionIntent::SESSION_KEY)),
    }
  end

  def submission_params
    params.fetch(AuthorizationRequest::RegistreWallet.model_name.singular, ActionController::Parameters.new)
  end

  def extract_authorization_request
    @authorization_request = AuthorizationRequest::RegistreWallet
      .includes(:organization)
      .find(params.expect(:authorization_request_id))
      .decorate
  end

  def model_to_track_for_impersonation
    @authorization_request
  end
end
