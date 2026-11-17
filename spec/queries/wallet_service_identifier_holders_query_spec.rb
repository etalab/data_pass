RSpec.describe WalletServiceIdentifierHoldersQuery do
  subject(:holders) { described_class.new(authorization_request).perform }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, organization:, wallet_service_identifier: 'libre-service') }

  def create_request(*traits, organization:, identifier: 'libre-service')
    applicant = create(:user).tap { |user| user.add_to_organization(organization, current: true) }
    create(:authorization_request, :registre_wallet, *traits, organization:, applicant:, wallet_service_identifier: identifier)
  end

  it 'finds the requests of every establishment of the SIREN that hold the identifier' do
    same_establishment = create_request(:submitted, organization:)
    other_establishment = create_request(:validated, organization: create(:organization, siret: '21920023500022'))

    expect(holders).to contain_exactly(same_establishment, other_establishment)
  end

  it 'leaves out drafts, other identifiers, other SIRENs and the request itself' do
    create_request(:draft, organization:)
    create_request(:submitted, organization:, identifier: 'autre-service')
    create_request(:submitted, organization: create(:organization, siret: '32816124500027'))

    expect(holders).to be_empty
  end
end
