class WalletRegistry::RequestVerification
  attr_reader :authorization_request, :identity

  delegate :points, :point_for, :remaining_points, :summary, :siret, to: :identity

  def initialize(authorization_request, latest_checks: nil)
    @authorization_request = authorization_request
    @identity = WalletRegistry::IdentityVerification.new(authorization_request, latest_checks:)
  end

  def editable?
    authorization_request.submitted?
  end

  def registrable?
    editable? && remaining_points.empty?
  end
end
