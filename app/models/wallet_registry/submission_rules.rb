class WalletRegistry::SubmissionRules
  def initialize(authorization_request)
    @authorization_request = authorization_request
  end

  def violations
    [
      (:public_sector_unknown if public_sector_unknown?),
    ].compact
  end

  def executive_reconnection_required?
    return !authorization_request.wallet_public_sector? if sector_known?

    applicant_certified_executive?
  end

  def executive_recertified_during?(submission_intent, user)
    submission_intent.certified_after_issue?(dirigeant_verified_at(user))
  end

  private

  attr_reader :authorization_request

  def public_sector_unknown?
    !sector_known? && !authorization_request.identity_pending?
  end

  def sector_known?
    authorization_request.identity_public_sector.present?
  end

  def applicant_certified_executive?
    dirigeant_verified_at(authorization_request.applicant).present?
  end

  def dirigeant_verified_at(user)
    user.organizations_users.find_by(organization: authorization_request.organization)&.dirigeant_verified_at
  end
end
