module DemandesHabilitations::CommonHelper
  def render_accepted_tos_checkboxes(authorization_request, locals = {})
    locals[:f] ||= build_form_builder(authorization_request)

    render partial: 'demandes_habilitations/accepted_tos_checkboxes', locals: { authorization_request:, **locals }
  end

  private

  def build_form_builder(authorization_request)
    AuthorizationRequestFormBuilder.new(
      'authorization_request',
      authorization_request,
      self,
      {}
    )
  end
end
