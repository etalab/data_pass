class WalletRegistry::IdentityVerification
  ANNEX_NUMBERS = {
    legal_name: 1,
    service_name: 2,
    siren: 3,
    address: 4,
    website: 5,
    country_code: 6,
    public_sector: 11,
    entitlement: 12,
  }.freeze
  RELIABLE_SOURCES = %i[sirene sirene_partial found_in_sirene registry public_sector_list].freeze

  attr_reader :authorization_request

  delegate :organization, to: :authorization_request

  def initialize(authorization_request, latest_checks: nil)
    @authorization_request = authorization_request
    @latest_checks = latest_checks
  end

  def points
    @points ||= ANNEX_NUMBERS.map { |key, annex_number| point(key, annex_number) }
  end

  def point_for(key)
    points.find { |identity_point| identity_point.key.to_s == key.to_s }
  end

  def summary
    states = points.map(&:state)

    { conforming: states.count(:conforming), non_conforming: states.count(:non_conforming), to_verify: states.count(:to_verify) }
  end

  def editable?
    authorization_request.submitted?
  end

  def remaining_points
    points.reject { |identity_point| identity_point.state == :conforming }
  end

  def registrable?
    editable? && remaining_points.empty?
  end

  def siret
    authorization_request.identity_siret.presence || organization&.siret
  end

  private

  def legal_name_point
    { value: authorization_request.identity_legal_name, source: sirene_source }
  end

  def service_name_point
    { value: authorization_request.wallet_service_name, source: service_name_source, proof: service_name_proof, depends_on: service_name_dependencies }
  end

  def siren_point
    { value: siret&.first(9), source: :sirene }
  end

  def address_point
    { value: authorization_request.identity_address, source: sirene_source, depends_on: [siret] }
  end

  def website_point
    { value: authorization_request.wallet_website_url.presence, source: :declared, depends_on: website_dependencies }
  end

  def country_code_point
    { value: WalletRegistry::COUNTRY_CODE, source: :registry }
  end

  def public_sector_point
    { value: public_sector, source: :public_sector_list }
  end

  def entitlement_point
    { value: authorization_request.wallet_entitlement, source: :registry, depends_on: [authorization_request.wallet_intended_uses.any?] }
  end

  def point(key, annex_number)
    attributes = { proof: nil, depends_on: [] }.merge(send(:"#{key}_point"))
    fingerprint = WalletRegistry::IdentityPoint.fingerprint_of(key, attributes[:value], attributes[:source], *attributes.delete(:depends_on))

    WalletRegistry::IdentityPoint.new(key:, annex_number:, fingerprint:, check: applicable_check(key, fingerprint), **attributes)
  end

  def applicable_check(key, fingerprint)
    check = latest_checks[key.to_s]

    check if check&.fingerprint == fingerprint
  end

  def website_dependencies
    [authorization_request.identity_legal_name, siret&.first(9), authorization_request.last_submitted_at&.utc&.iso8601(6)]
  end

  def service_name_dependencies
    [service_name_proof&.blob&.checksum, authorization_request.identity_legal_name, authorization_request.wallet_website_url.presence]
  end

  def latest_checks
    @latest_checks ||= WalletRegistry::IdentityCheck.includes(:user).latest_by_point(authorization_request)
  end

  def sirene_source
    authorization_request.wallet_identity_state == :non_diffusible ? :sirene_partial : :sirene
  end

  def service_name_source
    if authorization_request.wallet_service_name_sirene_kind.present?
      :found_in_sirene
    elsif service_name_proof
      :declared_with_proof
    else
      :declared
    end
  end

  def service_name_proof
    return @service_name_proof if defined?(@service_name_proof)

    @service_name_proof = authorization_request.wallet_service_name_proof.attachments.first
  end

  def public_sector
    authorization_request.wallet_public_sector? unless authorization_request.identity_public_sector.nil?
  end
end
