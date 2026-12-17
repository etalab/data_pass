RSpec.describe WalletRegistry::ApplicantCapacity do
  let(:organization) { create(:organization) }
  let(:applicant) { create(:user).tap { |user| user.add_to_organization(organization, current: true) } }

  def capacity(public_sector:)
    described_class.new(organization:, applicant:, public_sector:)
  end

  context 'when the applicant is a certified executive of the organization' do
    before { applicant.organizations_users.find_by(organization:).update!(dirigeant_verified_at: 1.day.ago) }

    it 'acts as a public agent in a public organization' do
      expect([capacity(public_sector: true).public_agent?, capacity(public_sector: true).executive?]).to eq([true, false])
    end

    it 'acts as an executive in a private company or an organization whose sector is unknown' do
      expect([capacity(public_sector: false).executive?, capacity(public_sector: nil).executive?]).to eq([true, true])
    end
  end

  context 'when the applicant is not a certified executive of the organization' do
    it 'is neither an agent nor an executive of a private company' do
      expect([capacity(public_sector: false).public_agent?, capacity(public_sector: false).executive?]).to eq([false, false])
    end

    it 'does not count a certification for another organization' do
      applicant.add_to_organization(create(:organization), current: false)
      applicant.organizations_users.where.not(organization:).update_all(dirigeant_verified_at: 1.day.ago)

      expect(capacity(public_sector: false).executive?).to be false
    end
  end

  it 'knows that the sector is unknown' do
    expect([capacity(public_sector: nil).sector_unknown?, capacity(public_sector: false).sector_unknown?]).to eq([true, false])
  end

  it 'is not an executive without an applicant' do
    expect(described_class.new(organization:, applicant: nil, public_sector: false).executive?).to be false
  end
end
