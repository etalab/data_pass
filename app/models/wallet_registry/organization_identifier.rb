class WalletRegistry::OrganizationIdentifier
  SCHEME = 'FR-SIREN'.freeze
  OUTSIDE_PRODUCTION_QUALIFIER = 'sandbox'.freeze
  SIREN_LENGTH = 9

  def self.for(organization)
    siren = organization&.siret&.first(SIREN_LENGTH)
    return if siren.blank?

    [scheme, siren].join('.')
  end

  def self.scheme
    Rails.env.production? ? SCHEME : [SCHEME, OUTSIDE_PRODUCTION_QUALIFIER].join('.')
  end
end
