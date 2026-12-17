class WalletRegistry::ExecutiveSubmissionsController < AuthorizationRequestFormsController
  EXECUTIVE_REFUSAL_REASONS = %w[acr_not_dirigeant siret_outside_siren identity_mismatch organization_without_siren].freeze

  before_action :extract_authorization_request

  def create
    authorize @authorization_request, :submit_as_executive?

    organizer = StartWalletExecutiveSubmission.call(authorization_request: @authorization_request, authorization_request_params:, user: current_user)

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
      clean_wizard_step!
      success_message_for_authorization_request(@authorization_request, key: submit_message_key)

      redirect_to dashboard_path
    else
      @wallet_submission_refusal = wallet_submission_refusal(organizer.error)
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

  def wallet_submission_refusal(error)
    return :resume if reconnection_interrupted?

    case error.try(:dig, :key)
    when :wallet_submission_intent_invalid then :resume
    when :wallet_executive_not_certified then :executive_not_certified
    end
  end

  def reconnection_interrupted?
    verification = flash[:dirigeant_verification] || {}

    verification['status'] == 'failure' && EXECUTIVE_REFUSAL_REASONS.exclude?(verification['reason'])
  end

  def extract_authorization_request
    @authorization_request = authorization_request_class
      .includes(:organization)
      .find(params.expect(:authorization_request_id))
      .decorate
  end
end
