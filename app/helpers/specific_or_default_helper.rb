module SpecificOrDefaultHelper
  def form_block_partial(authorization_request, block)
    specific_or_default_path(
      specific_paths: [authorization_request.form.uid.tr('-', '_'), authorization_request.definition.id].map { |folder| "authorization_request_forms/blocks/#{folder}/#{block}" },
      default_path: "authorization_request_forms/blocks/default/#{block}"
    )
  end

  def editable_block_partial(authorization_request, block_id)
    specific_or_default_path(
      specific_paths: ["authorization_request_forms/blocks/#{authorization_request.definition.id}/#{block_id}"],
      default_path: "authorization_request_forms/blocks/default/#{block_id}"
    )
  end

  def summary_block_partial(authorization_request, block_id)
    specific_or_default_path(
      specific_paths: ["authorization_requests/blocks/#{authorization_request.definition.id}/#{block_id}"],
      default_path: "authorization_requests/blocks/default/#{block_id}"
    )
  end

  def unauthenticated_start_partial(authorization_definition)
    specific_or_default_path(
      specific_paths: ["authorization_requests/unauthenticated_start/#{authorization_definition.id}/start"],
      default_path: 'authorization_requests/unauthenticated_start/default_start'
    )
  end

  def form_header_partial(authorization_request)
    specific_or_default_path(
      specific_paths: ["authorization_request_forms/#{authorization_request.definition.id}/header"],
      default_path: 'authorization_request_forms/build/header'
    )
  end

  def form_body_partial(authorization_request)
    specific_or_default_path(
      specific_paths: ["authorization_request_forms/#{authorization_request.definition.id}/body"],
      default_path: 'authorization_request_forms/body'
    )
  end

  def archive_buttons_partial(authorization_request)
    specific_or_default_path(
      specific_paths: ["archive_authorization_requests/#{authorization_request.definition.id}/buttons"],
      default_path: 'archive_authorization_requests/buttons'
    )
  end

  def introduction_template(authorization_definition)
    specific_or_default_path(
      specific_paths: ["authorization_request_forms/introductions/#{authorization_definition.id}"],
      default_path: 'authorization_request_forms/introductions/show',
      partial: false
    )
  end

  def summary_template(authorization_definition)
    specific_or_default_path(
      specific_paths: ["authorization_request_forms/#{authorization_definition.id}/summary"],
      default_path: 'authorization_request_forms/summary',
      partial: false
    )
  end

  def autosave_step_partial(authorization_request, step)
    return if step.blank?

    specific_or_default_path(
      specific_paths: ["authorization_request_forms/#{authorization_request.definition.id}/autosave/#{step}"],
      default_path: nil
    )
  end

  def specific_or_default_path(specific_paths:, default_path:, partial: true)
    specific_paths.find { |path| lookup_context.exists?(path, [], partial) } || default_path
  end
end
