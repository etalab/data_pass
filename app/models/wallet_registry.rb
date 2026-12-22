module WalletRegistry
  COUNTRY_CODE = 'FR'.freeze

  REFERENCE_TABLES = %w[
    wallet_registry_rulebooks
    wallet_registry_rulebook_claims
  ].freeze
  SUPERVISORY_AUTHORITY = {
    'name' => 'Commission nationale de l’informatique et des libertés',
    'country' => COUNTRY_CODE,
    'formURI' => %w[https://www.cnil.fr/fr/plaintes].freeze
  }.freeze

  def self.table_name_prefix
    'wallet_registry_'
  end
end
