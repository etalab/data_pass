class Wallet::ServiceIdentifier
  FORMAT = /\A[a-z0-9]+(-[a-z0-9]+)*\z/

  def self.from_name(name)
    I18n.transliterate(name.to_s.downcase)
      .gsub(/[^a-z0-9]+/, '-')
      .gsub(/\A-+|-+\z/, '')
  end

  def self.proposal(name:, former_name:, identifier:)
    return if name.blank?
    return unless identifier.blank? || (name != former_name && identifier == from_name(former_name))

    from_name(name)
  end
end
