RSpec.describe WalletRegistry::VerificationTab do
  subject(:tab) { described_class.new(authorization_request, step: 'website', rejected_check:) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, organization:, applicant: create(:user, current_organization: organization)) }
  let(:rejected_check) { nil }
  let(:website) { tab.points.find { |point| point.key == :website } }
  let(:legal_name) { tab.points.find { |point| point.key == :legal_name } }

  it 'points at the point of the current step' do
    expect(tab.current_point.key).to eq(:website)
  end

  it 'has no current point on the overview and the decision' do
    expect(%w[overview decision].map { |step| described_class.new(authorization_request, step:).current_point }).to eq([nil, nil])
  end

  it 'offers an empty check for a point nobody has judged yet' do
    expect(tab.check_in_form(website)).to have_attributes(point: 'website', result: nil, persisted?: false)
  end

  context 'with a check recorded for the point' do
    let(:verifier) { create(:user, :wallet_verifier) }

    before do
      RecordWalletIdentityCheck.call(authorization_request:, user: verifier, identity_check_params: { point: 'website', result: 'conforming', fingerprint: website.fingerprint })
    end

    it 'offers the recorded check' do
      reloaded = described_class.new(authorization_request.reload, step: 'website')

      expect(reloaded.check_in_form(reloaded.current_point)).to be_persisted
    end
  end

  context 'with a rejected check on the website' do
    let(:rejected_check) { WalletRegistry::IdentityCheck.new(point: 'website', result: 'non_conforming') }

    it 'offers the rejected check for its point, so the verifier sees what they chose' do
      expect(tab.check_in_form(website)).to be(rejected_check)
    end

    it 'does not offer it for another point' do
      expect(tab.check_in_form(legal_name)).not_to be(rejected_check)
    end
  end
end
