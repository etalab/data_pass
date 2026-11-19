module Molecules::WalletRegistry::PhoneFormatting
  private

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
