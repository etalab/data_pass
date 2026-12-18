class WalletRegistry::Eligibility
  def initialize(organization:, applicant:)
    @organization = organization
    @applicant = applicant
  end

  def capacity
    return :public_agent if capacity_rule.public_agent?
    return :executive if capacity_rule.executive?

    :sector_pending if capacity_rule.sector_unknown?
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

  def capacity_rule
    @capacity_rule ||= WalletRegistry::ApplicantCapacity.new(organization:, applicant:, public_sector: organization_public_sector)
  end

  def organization_public_sector
    return false if organization.blank? || self_declared_link?
    return unless sector_classification.known?

    sector_classification.public_sector?
  end

  def private_company?
    organization.present? && sector_classification.known? && !sector_classification.public_sector?
  end

  def sector_classification
    @sector_classification ||= PublicSectorClassification.new(organization)
  end

  def self_declared_link?
    applicant_link_to_organization.exists?(manual: true)
  end

  def applicant_link_to_organization
    return OrganizationsUser.none if applicant.blank? || organization.blank?

    applicant.organizations_users.where(organization:)
  end
end
