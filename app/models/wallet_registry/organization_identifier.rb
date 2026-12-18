class WalletRegistry::OrganizationIdentifier
  SCHEME = 'FR-SIREN'.freeze
  OUTSIDE_PRODUCTION_QUALIFIER = 'sandbox'.freeze

  def self.for(siren)
    return if siren.blank?

    [scheme, siren].join('.')
  end

  def self.scheme
    Rails.env.production? ? SCHEME : [SCHEME, OUTSIDE_PRODUCTION_QUALIFIER].join('.')
  end
end
