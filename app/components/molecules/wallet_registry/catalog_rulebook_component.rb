class Molecules::WalletRegistry::CatalogRulebookComponent < ApplicationComponent
  def initialize(authorization_request:, use:, rulebook:, embedded:)
    @authorization_request = authorization_request
    @use = use
    @rulebook = rulebook
    @embedded = embedded
  end

  private

  attr_reader :authorization_request, :use, :rulebook, :embedded

  def already_added?
    use.rulebook_for(rulebook.id).present?
  end

  def add_label
    safe_join([t('.add'), tag.span(" #{rulebook.name}", class: 'fr-sr-only')])
  end

  def command
    "add_attestation:#{use.id}:#{rulebook.id}"
  end

  def step_action_url
    authorization_request_form_wallet_intended_uses_path(form_uid: authorization_request.form_uid, authorization_request_id: authorization_request.id)
  end
end
