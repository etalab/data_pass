class Molecules::WalletRegistry::ContactsSummaryComponent < ApplicationComponent
  include Molecules::WalletRegistry::PhoneFormatting

  def initialize(authorization_request:, wording_scope:)
    @authorization_request = authorization_request
    @wording_scope = wording_scope
  end

  private

  attr_reader :authorization_request, :wording_scope

  def summary_wording(key, **)
    t("#{wording_scope}.summary.#{key}", **)
  end

  def applicant
    authorization_request.applicant
  end

  def applicant_name
    [applicant.given_name, applicant.family_name].compact_blank.map { |name| name.gsub(/[[:alpha:]]+/) { |word| word.downcase.capitalize } }.join(' ').presence || applicant.email
  end

  def applicant_link
    capacity = { 'true' => :public_agent, nil => :unknown }.fetch(authorization_request.identity_public_sector, :executive)

    summary_wording("applicant.capacity.#{capacity}", organization: applicant_organization_kind)
  end

  def applicant_organization_kind
    legal_category_code = authorization_request.identity_legal_category_code.presence || 'default'

    summary_wording("applicant.organization_kinds.#{legal_category_code}", default: summary_wording('applicant.organization_kinds.default'))
  end

  def contact_value(contact_type, attribute)
    value = authorization_request.public_send("#{contact_type}_#{attribute}")
    return t('authorization_requests.shared.not_filled') if value.blank?

    attribute == :phone_number ? formatted_phone(value) : value
  end

  def contact_name(contact_type)
    authorization_request.decorate.contact_full_name(contact_type).presence || t('authorization_requests.shared.not_filled')
  end

  def contact_title(contact_type)
    t("#{wording_scope}.#{contact_type}.title")
  end
end
