class Organisms::WalletRegistry::IntendedUsesComponent < ApplicationComponent
  def initialize(authorization_request:, form:, opened_use_id: nil, focus: nil)
    @authorization_request = authorization_request
    @form = form
    @opened_use_id = opened_use_id.presence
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

  def client_wordings
    {
      purposeCounter: t('organisms.wallet_registry.intended_use_component.fields.purpose.counter', count: '__count__', max: WalletRegistry::IntendedUse::PURPOSE_MAX_LENGTH),
      claimsCount: plural_wordings('organisms.wallet_registry.attestation_component.claims_count'),
      groupCount: plural_wordings('organisms.wallet_registry.attestation_component.group_count'),
      attestationsTotal: plural_wordings('wallet_registry.intended_use.totals.attestations'),
      claimsTotal: plural_wordings('wallet_registry.intended_use.totals.claims'),
      noAttestation: t('wallet_registry.intended_use.totals.none'),
      edit: t('molecules.wallet_registry.intended_use_header_component.edit'),
      collapse: t('molecules.wallet_registry.intended_use_header_component.collapse'),
      showClaims: t('organisms.wallet_registry.attestation_component.show_claims'),
      hideClaims: t('organisms.wallet_registry.attestation_component.hide_claims')
    }.to_json
  end

  def plural_wordings(key)
    one = t("#{key}.one", count: '__count__')

    { zero: t("#{key}.zero", count: '__count__', default: one), one:, other: t("#{key}.other", count: '__count__') }
  end
end
