RSpec.describe WalletRegistry::SubmissionRules do
  subject(:rules) { described_class.new(authorization_request) }

  let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:) }
  let(:organization) { create(:organization, siret:) }
  let(:siret) { '21920023500014' }

  describe '#violations' do
    context 'with a public organization whose identity Sirene gave' do
      it { expect(rules.violations).to be_empty }
    end

    context 'when Sirene did not answer yet (RG9)' do
      let(:organization) { create(:organization, siret:).tap { |org| org.update!(insee_payload: nil) } }

      it 'only waits for the identity, the unknown sector having the same cause' do
        expect(rules.violations).to eq([:official_identity_awaited])
      end
    end

    context 'when Sirene withholds the address of a non diffusible establishment (RG9)' do
      let(:siret) { '12345678900015' }

      it 'waits for the identity, and still requires the recertification of the executive of this company' do
        expect(rules.violations).to eq(%i[official_identity_awaited executive_recertification_missing])
      end
    end

    context 'when the organization is closed' do
      before do
        payload = organization.insee_payload.deep_dup
        payload['etablissement']['periodesEtablissement'].find { |period| period['dateFin'].nil? }['etatAdministratifEtablissement'] = 'F'
        organization.insee_payload = payload
      end

      it { expect(rules.violations).to eq([:organization_closed]) }
    end

    context 'when the public sector of the organization is unknown' do
      let(:siret) { '13002526500013' }

      before { organization.insee_payload = organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'categorieJuridiqueUniteLegale' => nil } }) }

      it { expect(rules.violations).to eq([:public_sector_unknown]) }
    end

    context 'with a private company' do
      let(:siret) { '32816124500027' }

      it 'requires the executive to be recertified by ProConnect, whatever the path' do
        expect(rules.violations).to eq([:executive_recertification_missing])
      end

      it 'lets the executive go to ProConnect once the rest is valid' do
        authorization_request.wallet_executive_recertification = :awaited

        expect(rules.violations).to be_empty
      end

      it 'accepts a recertification obtained after the click' do
        authorization_request.wallet_executive_recertification = :obtained

        expect(rules.violations).to be_empty
      end
    end
  end

  describe '#executive_reconnection_required?' do
    it 'is not required from a public agent' do
      expect(rules.executive_reconnection_required?).to be false
    end

    context 'with a private company' do
      let(:siret) { '32816124500027' }

      it { expect(rules.executive_reconnection_required?).to be true }
    end

    context 'when the sector is still unknown' do
      let(:organization) { create(:organization, siret:).tap { |org| org.update!(insee_payload: nil) } }

      it { expect(rules.executive_reconnection_required?).to be false }

      it 'is still required from a certified executive of the organization (DPP-464)' do
        authorization_request.applicant.add_to_organization(organization).update!(dirigeant_verified_at: 1.day.ago)

        expect(rules.executive_reconnection_required?).to be true
      end
    end
  end

  describe '#executive_recertified_during?' do
    let(:siret) { '32816124500027' }
    let(:user) { create(:user) }
    let(:issued_at) { Time.zone.parse('2026-11-19 10:00:00') }
    let(:intent) { WalletRegistry::SubmissionIntent.issue(authorization_request: build_stubbed(:authorization_request, :registre_wallet), user:, now: issued_at) }

    before { user.add_to_organization(organization).update!(dirigeant_verified_at:) }

    context 'when ProConnect certified the executive after the click' do
      let(:dirigeant_verified_at) { issued_at + 1.minute }

      it { expect(rules.executive_recertified_during?(intent, user)).to be true }
    end

    context 'when the certification predates the click' do
      let(:dirigeant_verified_at) { issued_at - 1.day }

      it { expect(rules.executive_recertified_during?(intent, user)).to be false }
    end

    context 'when the executive is not certified' do
      let(:dirigeant_verified_at) { nil }

      it { expect(rules.executive_recertified_during?(intent, user)).to be false }
    end
  end
end
