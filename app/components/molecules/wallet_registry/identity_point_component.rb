class Molecules::WalletRegistry::IdentityPointComponent < ApplicationComponent
  ANNUAIRE_ENTREPRISES_URL = 'https://annuaire-entreprises.data.gouv.fr'.freeze
  STATE_BADGES = { to_verify: :info, conforming: :success, non_conforming: :error }.freeze
  ORGANIZATION_LINKED_POINTS = %i[legal_name siren].freeze

  def initialize(point:, verification:, identity_check: nil, focus: false)
    @point = point
    @verification = verification
    @identity_check = identity_check
    @focus = focus
  end

  def self.dom_id(key)
    "identity-point-#{key}"
  end

  def displayed_value
    case point.key
    when :website then point.value || I18n.t('molecules.wallet_registry.identity_point_component.values.no_website')
    when :public_sector then public_sector_value
    when :entitlement then I18n.t('molecules.wallet_registry.identity_point_component.values.entitlement', entitlement: point.value)
    else point.value.presence || I18n.t('molecules.wallet_registry.identity_point_component.values.missing')
    end
  end

  private

  attr_reader :point, :verification, :focus

  delegate :authorization_request, :siret, to: :verification

  def identity_check
    @identity_check || point.check || WalletRegistry::IdentityCheck.new(point: point.key)
  end

  def point_label
    t(".labels.#{point.key}")
  end

  def source_badge_class
    ['fr-badge fr-badge--sm fr-badge--no-icon fr-ml-1w', point.declared_source? ? 'fr-badge--yellow-tournesol' : nil].compact.join(' ')
  end

  def public_sector_value
    I18n.t("molecules.wallet_registry.identity_point_component.values.public_sector.#{point.value.nil? ? 'unknown' : point.value}")
  end

  def status(part)
    Molecules::WalletRegistry::IdentityPointStatusComponent.new(point:, part:)
  end

  def help_text
    t(".help.#{point.key}.#{help_variant}", organization: verification.authorization_request.wallet_organization_name, service_name: authorization_request.wallet_service_name, siret:)
  end

  def help_variant
    return point.value ? :declared : :none if point.key == :website

    point.source
  end

  def help_link
    if organization_linked?
      [t('.links.organization'), "#{ANNUAIRE_ENTREPRISES_URL}/entreprise/#{siret&.first(9)}"]
    elsif point.key == :address
      [t('.links.establishment'), "#{ANNUAIRE_ENTREPRISES_URL}/etablissement/#{siret}"]
    elsif point.key == :website && authorization_request.wallet_website_link
      [t('.links.website'), authorization_request.wallet_website_link]
    end
  end

  def organization_linked?
    ORGANIZATION_LINKED_POINTS.include?(point.key) || point.source == :found_in_sirene
  end

  def malware_badge
    safety_state = point.proof.malware_scan&.safety_state || 'absent'

    tag.p(t("malware_scan.label.#{safety_state}"), class: "fr-badge fr-badge--sm fr-badge--#{t("malware_scan.badge_class.#{safety_state}")} fr-ml-1w")
  end

  def form_url
    helpers.verification_wallet_registry_request_identity_checks_path(authorization_request)
  end

  def result_errors
    identity_check.errors.full_messages_for(:result)
  end

  def result_fieldset_class
    ['fr-fieldset fr-mt-2w', result_errors.any? ? 'fr-fieldset--error' : nil].compact.join(' ')
  end

  def result_fieldset_labelledby
    ["#{form_namespace}-result-legend", result_errors.any? ? "#{form_namespace}-result-messages" : nil].compact.join(' ')
  end

  def autofocus_reason?
    focus && identity_check.errors.include?(:reason)
  end

  def autofocus_result?(result)
    focus && !autofocus_reason? && result == (identity_check.result || 'conforming')
  end

  def form_namespace
    self.class.dom_id(point.key)
  end
end
