class WalletRegistry::RulebookFormat
  SD_JWT = 'dc+sd-jwt'.freeze
  MDOC = 'mso_mdoc'.freeze
  LABELS = { SD_JWT => 'SD-JWT VC', MDOC => 'mdoc' }.freeze

  attr_reader :format, :type_identifier

  def self.sd_jwt(vct)
    new(SD_JWT, vct)
  end

  def self.mdoc(doctype)
    new(MDOC, doctype)
  end

  def initialize(format, type_identifier)
    @format = format
    @type_identifier = type_identifier
  end

  def label
    LABELS.fetch(format)
  end

  def sd_jwt?
    format == SD_JWT
  end

  def mdoc?
    format == MDOC
  end

  def meta
    sd_jwt? ? { 'vct_values' => [type_identifier] } : { 'doctype_value' => type_identifier }
  end

  def path_of(rulebook_claim)
    sd_jwt? ? rulebook_claim.sd_jwt_path : rulebook_claim.mdoc_path
  end

  def credential_for(rulebook_claims)
    {
      'format' => format,
      'meta' => meta,
      'claims' => rulebook_claims.filter_map { |claim| path_of(claim) }.map { |path| { 'path' => path } }
    }
  end
end
