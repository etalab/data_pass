class WalletRegistry::IdentityVerification
  RELIABLE_SOURCES = %i[sirene sirene_partial found_in_sirene registry public_sector_list].freeze

  attr_reader :authorization_request

  delegate :organization, to: :authorization_request

  def initialize(authorization_request, latest_checks: nil)
    @authorization_request = authorization_request
    @latest_checks = latest_checks
  end

  def points
    @points ||= organization_points + service_points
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

  def organization_points
    [
      point(:legal_name, 1, authorization_request.identity_legal_name, sirene_source),
      point(:service_name, 2, authorization_request.wallet_service_name, service_name_source, proof: service_name_proof),
      point(:siren, 3, siret&.first(9), :sirene),
      point(:address, 4, authorization_request.identity_address, sirene_source),
    ]
  end

  def service_points
    [
      point(:website, 5, authorization_request.wallet_website_url.presence, :declared),
      point(:country_code, 6, WalletRegistry::COUNTRY_CODE, :registry),
      point(:public_sector, 11, public_sector, :public_sector_list),
      point(:entitlement, 12, authorization_request.wallet_entitlement, :registry),
    ]
  end

  def point(key, annex_number, value, source, proof: nil)
    WalletRegistry::IdentityPoint.new(key:, annex_number:, value:, source:, proof:, check: latest_checks[key.to_s])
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
