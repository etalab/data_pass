class WalletRegistry::RulebookFormat
  attr_reader :type_identifier

  def self.offered(sd_jwt_vct:, mdoc_doctype:)
    [
      (WalletRegistry::RulebookFormat::SdJwt.new(sd_jwt_vct) if sd_jwt_vct.present?),
      (WalletRegistry::RulebookFormat::Mdoc.new(mdoc_doctype) if mdoc_doctype.present?)
    ].compact
  end

  def initialize(type_identifier)
    @type_identifier = type_identifier
  end

  def credential_for(rulebook_claims)
    paths = rulebook_claims.filter_map { |claim| path_of(claim) }
    return if paths.empty?

    {
      'format' => format,
      'meta' => meta,
      'claims' => paths.map { |path| { 'path' => path } }
    }
  end
end
