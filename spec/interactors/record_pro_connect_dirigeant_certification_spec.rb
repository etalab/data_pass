RSpec.describe RecordProConnectDirigeantCertification do
  subject(:record) { described_class.call(user:, organization:, verification:) }

  let(:user) { create(:user) }
  let(:organization) { user.current_organization }
  let(:verified_at) { Time.zone.now.change(usec: 0) }
  let(:verification) do
    {
      siren: organization.siret.first(9),
      siret: organization.siret,
      sub: user.external_id,
      acr: OmniAuth::Strategies::ProconnectDirigeant::DIRIGEANT_ACR_VALUE,
      amr: %w[pwd mfa],
      pro_connect_session_id: 'session-proconnect-42',
      identity_provider_id: nil,
      authenticated_at: nil,
      verified_at:
    }
  end

  it 'keeps the certification with the ProConnect connection that gave it' do
    expect(record.executive_certification).to have_attributes(verification.except(:verified_at).merge(user:, organization:, certified_at: verified_at))
  end

  it 'keeps the first certification of a ProConnect session when the dirigeant is verified again in it' do
    first_certification = record.executive_certification

    later_record = described_class.call(user:, organization:, verification: verification.merge(verified_at: verified_at + 1.minute))

    expect(later_record.executive_certification).to eq(first_certification)
    expect(first_certification.reload.certified_at).to eq(verified_at)
  end

  it 'keeps a new certification for another ProConnect session' do
    record

    expect {
      described_class.call(user:, organization:, verification: verification.merge(pro_connect_session_id: 'session-proconnect-43'))
    }.to change(WalletRegistry::ExecutiveCertification, :count).by(1)
  end

  it 'dates the dirigeant certification on the link between the user and the organization' do
    record

    expect(user.organizations_users.find_by(organization:).dirigeant_verified_at).to eq(verified_at)
  end

  it 'leaves the other organizations of the user uncertified' do
    other_organization = create(:organization)
    user.add_to_organization(other_organization)

    record

    expect(user.organizations_users.find_by(organization: other_organization).dirigeant_verified_at).to be_nil
  end
end
