module WalletRegistry
  COUNTRY_CODE = 'FR'.freeze

  REFERENCE_TABLES = %w[
    wallet_registry_rulebooks
    wallet_registry_rulebook_claims
  ].freeze

  def self.table_name_prefix
    'wallet_registry_'
  end
end
