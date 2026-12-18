class WalletRegistry::ApplicantCapacity
  def initialize(organization:, applicant:, public_sector:)
    @organization = organization
    @applicant = applicant
    @public_sector = public_sector
  end

  def public_agent?
    public_sector == true
  end

  def executive?
    !public_agent? && certified_executive?
  end

  def sector_unknown?
    public_sector.nil?
  end

  private

  attr_reader :organization, :applicant, :public_sector

  def certified_executive?
    return false if applicant.nil? || organization.nil?

    applicant.organizations_users.certified_dirigeant.exists?(organization:)
  end
end
