class Molecules::WalletRegistry::ContactsSummaryComponent < ApplicationComponent
  include Molecules::WalletRegistry::PhoneFormatting

  SCOPE = 'authorization_request_forms.registre_wallet.summary'.freeze

  def initialize(authorization_request:)
    @authorization_request = authorization_request
  end

  private

  attr_reader :authorization_request

  def applicant
    authorization_request.applicant
  end

  def applicant_name
    [applicant.given_name, applicant.family_name].compact_blank.map { |name| name.gsub(/[[:alpha:]]+/) { |word| word.downcase.capitalize } }.join(' ').presence || applicant.email
  end

  def applicant_link
    capacity = { 'true' => :public_agent, nil => :unknown }.fetch(authorization_request.identity_public_sector, :executive)
    organization = t("#{SCOPE}.applicant.organization_kinds.#{authorization_request.identity_legal_category_code}", default: t("#{SCOPE}.applicant.organization_kinds.default"))

    t("#{SCOPE}.applicant.capacity.#{capacity}", organization:)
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
    t("authorization_request_forms.registre_wallet.#{contact_type}.title")
  end
end
