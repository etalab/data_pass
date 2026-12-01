class AuthorizationRequestForms::IntroductionsController < AuthenticatedUserController
  helper AuthorizationRequestsHelpers
  helper DemandesHabilitations::CommonHelper

  allow_unauthenticated_access

  rescue_from StaticApplicationRecord::EntryNotFound do
    redirect_to root_path, alert: t('authorization_request_forms.form_not_found')
  end

  before_action :ensure_signed_in_user_not_banned!
  before_action :extract_authorization_request_form
  before_action :ensure_form_enabled

  def show
    prefill.capture(request.query_parameters)

    authorize @authorization_request_form, :new?

    return render(introduction_template, layout: 'form_introduction') if user_signed_in?

    save_redirect_path
    redirect_to_definition_page(formulaire: @authorization_request_form.id)
  rescue Pundit::NotAuthorizedError
    explain_unavailable_editor_form if editor_form?
    redirect_to_definition_page
  end

  private

  def introduction_template
    custom_template = "authorization_request_forms/introductions/#{definition.id}"

    template_exists?(custom_template) ? custom_template : 'authorization_request_forms/introductions/show'
  end

  def redirect_to_definition_page(formulaire: nil)
    redirect_to new_authorization_request_path(definition_id: definition.id, formulaire:)
  end

  def editor_form?
    @authorization_request_form.uid == 'api-entreprise-editeur'
  end

  def explain_unavailable_editor_form
    info_message(
      title: t('authorization_request_forms.new.editor_form_unavailable.title'),
      description: t('authorization_request_forms.new.editor_form_unavailable.description'),
      link: { label: t('authorization_request_forms.new.editor_form_unavailable.link'), url: editor_questionnaire_url },
    )
  end

  def editor_questionnaire_url
    EligibilityRule.find_by(definition_id: 'api_entreprise').options.find { |option| option.type == 'entreprise_ou_association' }.cta['url']
  end

  def prefill
    AuthorizationRequestPrefill.new(session, @authorization_request_form)
  end

  def definition
    @authorization_request_form.authorization_definition
  end

  def ensure_form_enabled
    raise StaticApplicationRecord::EntryNotFound unless definition.feature_flag_enabled?
  end

  def extract_authorization_request_form
    @authorization_request_form = AuthorizationRequestForm.find(params.expect(:form_uid)).decorate
  end
end
