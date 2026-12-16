class WalletRegistry::RulebookFormat
  attr_reader :type_identifier

  def initialize(type_identifier)
    @type_identifier = type_identifier
  end

  def credential_for(rulebook_claims)
    {
      'format' => format,
      'meta' => meta,
      'claims' => rulebook_claims.filter_map { |claim| path_of(claim) }.map { |path| { 'path' => path } }
    }
  end
end
