RSpec.describe WalletRegistry::SubmissionRules do
  subject(:rules) { described_class.new(authorization_request) }

  let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:) }
  let(:organization) { create(:organization, siret:) }
  let(:siret) { '21920023500014' }

  describe '#violations' do
    context 'with a public organization whose identity Sirene gave' do
      it { expect(rules.violations).to be_empty }
    end

    context 'when Sirene did not answer yet' do
      let(:organization) { create(:organization, siret:).tap { |org| org.update!(insee_payload: nil) } }

      it 'does not blame the sector, unknown for the same cause' do
        expect(rules.violations).to be_empty
      end
    end

    context 'when the public sector of the organization is unknown' do
      let(:siret) { '13002526500013' }

      before { organization.insee_payload = organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'categorieJuridiqueUniteLegale' => nil } }) }

      it { expect(rules.violations).to eq([:public_sector_unknown]) }
    end
  end
end
