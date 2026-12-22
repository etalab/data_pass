class WalletRegistry::OrganizationIdentifier
  def self.for(siren)
    return if siren.blank?

    scheme = Rails.env.production? ? 'FR-SIREN' : 'FR-SIREN.sandbox'
    "#{scheme}.#{siren}"
  end
end
