class AuthorizationRequestForms::WalletIntendedUsesStepController < AuthorizationRequestFormsController
  include AuthorizationRequestNestedRoute

  before_action :extract_authorization_request
  before_action :authorize_step_update

  private

  def act_on_step(organizer_class, **)
    organizer = organizer_class.call(authorization_request: @authorization_request, authorization_request_params:, user: current_user, **)

    flash[:error] = { 'title' => t('authorization_request_forms.wallet_intended_uses.failure.title') } unless organizer.success?
    redirect_to step_path(opened_use_id: organizer.opened_use&.id, focus: organizer.focus), status: :see_other
  end

  def step_path(opened_use_id:, focus:)
    authorization_request_form_build_path(
      form_uid: @authorization_request.form_uid,
      authorization_request_id: @authorization_request.id,
      id: I18n.t('wicked.wallet_intended_uses'),
      ouverte: opened_use_id,
      focus:,
      anchor: 'wallet-intended-uses'
    )
  end

  def authorize_step_update
    authorize @authorization_request, :update?
  end

  def user_not_authorized
    head :forbidden
  end
end
