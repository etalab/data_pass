class WalletRegistry::SubmissionRules
  def initialize(authorization_request)
    @authorization_request = authorization_request
  end

  def violations
    [
      (:public_sector_unknown if public_sector_unknown?),
    ].compact
  end

  private

  attr_reader :authorization_request

  def public_sector_unknown?
    !sector_known? && !authorization_request.identity_pending?
  end

  def sector_known?
    authorization_request.identity_public_sector.present?
  end
end
