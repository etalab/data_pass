RSpec.describe WalletRegistry::Eligibility do
  subject(:eligibility) { described_class.new(organization:, applicant: user) }

  let(:user) { create(:user, skip_organization_creation: true) }

  before { user.add_to_organization(organization, current: true, verified: true) }

  def certify_dirigeant_of(certified_organization, verified_at: Time.zone.now)
    user.add_to_organization(certified_organization).update!(dirigeant_verified_at: verified_at)
  end

  context 'when the organization belongs to the public sector' do
    let(:organization) { create(:organization, siret: '21920023500014') }

    it 'lets the applicant start as a public agent' do
      expect(eligibility.capacity).to eq(:public_agent)
      expect(eligibility.violation).to be_nil
    end

    it 'contradicts the answer of an executive' do
      expect(eligibility).to be_contradicted_by('dirigeant')
      expect(eligibility).not_to be_contradicted_by('agent')
    end

    context 'when ProConnect certified the applicant as its dirigeant' do
      before { user.organizations_users.find_by(organization:).update!(dirigeant_verified_at: Time.zone.now) }

      it 'still contradicts the answer of an executive' do
        expect(eligibility).to be_contradicted_by('dirigeant')
      end
    end
  end

  context 'when the applicant linked themself to a public organization' do
    let(:organization) { create(:organization, siret: '21920023500014') }

    before { user.organizations_users.find_by(organization:).update!(manual: true, verified: false) }

    it 'refuses the public agent capacity, the link not coming from the connection' do
      expect(eligibility.capacity).to be_nil
      expect(eligibility.violation).to eq(:self_declared_organization_link)
    end
  end

  context 'when the organization is a private company' do
    let(:organization) { create(:organization, siret: '32816124500027') }

    it 'asks for the dirigeant certification' do
      expect(eligibility.capacity).to be_nil
      expect(eligibility.violation).to eq(:executive_certification_required)
    end

    context 'when ProConnect certified the applicant as its dirigeant' do
      before { certify_dirigeant_of(organization) }

      it 'lets the applicant start as an executive' do
        expect(eligibility.capacity).to eq(:executive)
        expect(eligibility.violation).to be_nil
      end
    end

    it 'does not contradict the answer of an executive' do
      expect(eligibility).not_to be_contradicted_by('dirigeant')
    end

    context 'when the certification was given for another organization' do
      let(:certified_organization) { create(:organization) }

      before { certify_dirigeant_of(certified_organization) }

      it 'asks for the certification of this organization, naming the certified one' do
        expect(eligibility.violation).to eq(:executive_certified_for_another_organization)
        expect(eligibility.certified_organization).to eq(certified_organization)
      end
    end

    context 'when the certification dates back several months' do
      before { certify_dirigeant_of(organization, verified_at: 6.months.ago) }

      it 'lets the applicant start, the certification being renewed at submission' do
        expect(eligibility.capacity).to eq(:executive)
      end
    end
  end

  context 'when the sector of the organization is not known yet' do
    let(:organization) { create(:organization, siret: '32816124500027') }

    before { organization.update!(insee_payload: nil) }

    it 'lets the applicant start, the sector being checked at submission' do
      expect(eligibility.capacity).to eq(:sector_pending)
      expect(eligibility.violation).to be_nil
    end

    context 'when ProConnect certified the applicant as its dirigeant' do
      before { certify_dirigeant_of(organization) }

      it 'lets the applicant start as an executive' do
        expect(eligibility.capacity).to eq(:executive)
      end
    end

    context 'when the applicant linked themself to the organization' do
      before { user.organizations_users.find_by(organization:).update!(manual: true, verified: false) }

      it 'refuses to start before the sector is known' do
        expect(eligibility.violation).to eq(:self_declared_organization_link)
      end
    end
  end

  context 'when the applicant linked themself to a private company' do
    let(:organization) { create(:organization, siret: '32816124500027') }

    before { user.organizations_users.find_by(organization:).update!(manual: true, verified: false) }

    it 'still asks for the dirigeant certification, which checks the company' do
      expect(eligibility.violation).to eq(:executive_certification_required)
    end
  end
end
