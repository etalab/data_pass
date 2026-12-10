class WalletRegistry::RulebookFormat
  SD_JWT = 'dc+sd-jwt'.freeze
  MDOC = 'mso_mdoc'.freeze
  LABELS = { SD_JWT => 'SD-JWT VC', MDOC => 'mdoc' }.freeze
  FORMATS = { sd_jwt: SD_JWT, mdoc: MDOC }.freeze

  attr_reader :format, :type_identifier

  def self.for(kind, type_identifier)
    return WalletRegistry::RulebookFormat::Missing.new if type_identifier.blank?

    new(FORMATS.fetch(kind), type_identifier)
  end

  def initialize(format, type_identifier)
    @format = format
    @type_identifier = type_identifier
  end

  def offered? = true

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
