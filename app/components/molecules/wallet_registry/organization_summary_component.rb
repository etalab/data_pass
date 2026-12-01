class Molecules::WalletRegistry::OrganizationSummaryComponent < ApplicationComponent
  include Molecules::WalletRegistry::IdentityFormatting

  def initialize(authorization_request:)
    @authorization_request = authorization_request
  end

  private

  attr_reader :authorization_request

  def sirene_available?
    %i[sirene non_diffusible].include?(authorization_request.wallet_identity_source)
  end

  def legal_name
    authorization_request.identity_legal_name.presence || missing_identity_value
  end

  def address
    authorization_request.identity_address.present? ? formatted_address : missing_identity_value
  end

  def address_withheld_from_public?
    authorization_request.identity_address.present? && authorization_request.wallet_publishable_address.nil?
  end

  def missing_identity_value
    authorization_request.identity_pending? ? t('.loading') : t('.not_filled')
  end

  def support_channels
    [
      authorization_request.wallet_support_url,
      authorization_request.wallet_support_email,
      formatted_phone(authorization_request.wallet_support_phone).presence,
    ].compact_blank
  end

  def not_registered_elsewhere
    authorization_request.wallet_not_registered_elsewhere ? t('.declared') : t('.not_declared')
  end

  def value_or_not_filled(value)
    value.presence || t('.not_filled')
  end

  def formatted_phone(value)
    digits = value.to_s.gsub(/[\s.()-]/, '')

    case digits
    when /\A(?:0|\+33)([1-9]\d{8})\z/ then in_pairs("0#{::Regexp.last_match(1)}")
    when /\A(\+(?:262|508|590|594|596|681|687|689))(\d{6,9})\z/ then "#{::Regexp.last_match(1)} #{in_pairs(::Regexp.last_match(2))}"
    else value
    end
  end

  def in_pairs(digits)
    digits.reverse.scan(/\d{1,2}/).map(&:reverse).reverse.join(' ')
  end
end
