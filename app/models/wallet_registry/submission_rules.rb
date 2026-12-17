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

  def applicant_capacity
    return applicant_certified_executive? ? :executive : :unknown unless sector_known?
    return :public_agent if authorization_request.wallet_public_sector?

    applicant_certified_executive? ? :executive : :executive_verification_required
  end

  def executive_recertification_required?
    %i[executive executive_verification_required].include?(applicant_capacity)
  end

  private

  attr_reader :authorization_request

  def organization_closed?
    !creation_rules.organization_active?
  end

  def executive_recertification_missing?
    executive_recertification_required? && authorization_request.wallet_executive_recertification.nil?
  end

  def public_sector_unknown?
    !sector_known? && !official_identity_awaited?
  end

  def sector_known?
    authorization_request.identity_public_sector.present?
  end

  def applicant_certified_executive?
    applicant = authorization_request.applicant
    return false if applicant.nil?

    applicant.organizations_users.certified_dirigeant.exists?(organization: authorization_request.organization)
  end

  def creation_rules
    AuthorizationRequestCreationRules.for_request_class(authorization_request.class, organization: authorization_request.organization)
  end
end
