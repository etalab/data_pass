class Organisms::WalletRegistry::IntendedUsesComponent < ApplicationComponent
  def initialize(authorization_request:, form:, opened_use_id: nil, focus: nil)
    @authorization_request = authorization_request
    @form = form
    @opened_use_id = opened_use_id.to_s.presence
    @focus = focus
  end

  private

  attr_reader :authorization_request, :form, :opened_use_id, :focus

  def uses
    @uses ||= authorization_request.wallet_intended_uses_with_rulebooks
  end

  def open?(use)
    return use.id.to_s == opened_use_id if opened_use_id
    return use.errors.any? if authorization_request.errors.any?

    use == uses.last
  end

  def focus_for(use)
    focus if opened_use_id && use.id.to_s == opened_use_id
  end

  def add_use_focused?
    focus == 'add_use'
  end

  def add_use_path
    authorization_request_form_wallet_intended_uses_path(form_uid: authorization_request.form_uid, authorization_request_id: authorization_request.id)
  end

  def previewed_use
    uses.find { |use| open?(use) } || uses.first
  end
end
