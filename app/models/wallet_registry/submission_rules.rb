class WalletRegistry::SubmissionRules
  def initialize(authorization_request)
    @authorization_request = authorization_request
  end

  def violations
    [
      (:official_identity_awaited if official_identity_awaited?),
      (:organization_closed if organization_closed?),
      (:public_sector_unknown if public_sector_unknown?),
      (:executive_recertification_missing if executive_recertification_missing?),
    ].compact
  end

  def official_identity_awaited?
    !authorization_request.identity_retrieved? || authorization_request.identity_address.blank?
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

  def organization_closed?
    !creation_rules.organization_active?
  end

  def executive_recertification_missing?
    executive_reconnection_required? && authorization_request.wallet_executive_recertification.nil?
  end

  def public_sector_unknown?
    !sector_known? && !official_identity_awaited?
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

  def creation_rules
    AuthorizationRequestCreationRules.for_request_class(authorization_request.class, organization: authorization_request.organization)
  end
end
