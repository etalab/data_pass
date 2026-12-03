class WalletRegistry::Eligibility
  def initialize(organization:, applicant:)
    @organization = organization
    @applicant = applicant
  end

  def capacity
    return :public_agent if public_organization? && !self_declared_link?
    return :executive if certified_executive?

    :sector_pending if sector_unknown? && !self_declared_link?
  end

  def violation
    return if capacity.present?
    return :self_declared_organization_link if self_declared_link? && !private_company?
    return :executive_certified_for_another_organization if certified_organization.present?

    :executive_certification_required
  end

  def contradicted_by?(answer)
    answer == 'dirigeant' && capacity == :public_agent
  end

  def certified_organization
    return if applicant.blank?

    applicant.organizations_users.certified_dirigeant.where.not(organization:).first&.organization
  end

  attr_reader :organization

  private

  attr_reader :applicant

  def public_organization?
    organization.present? && sector_classification.public_sector?
  end

  def private_company?
    organization.present? && sector_classification.known? && !sector_classification.public_sector?
  end

  def sector_unknown?
    organization.present? && !sector_classification.known?
  end

  def sector_classification
    @sector_classification ||= PublicSectorClassification.new(organization)
  end

  def certified_executive?
    applicant_link_to_organization.certified_dirigeant.exists?
  end

  def self_declared_link?
    applicant_link_to_organization.exists?(manual: true)
  end

  def applicant_link_to_organization
    return OrganizationsUser.none if applicant.blank? || organization.blank?

    applicant.organizations_users.where(organization:)
  end
end
