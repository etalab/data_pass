RSpec.describe WalletServiceIdentifierConflictsQuery do
  subject(:conflicts) { described_class.new(authorization_request).perform }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, organization:, wallet_service_identifier: 'libre-service') }

  def create_request(*traits, organization:, identifier: 'libre-service')
    applicant = create(:user).tap { |user| user.add_to_organization(organization, current: true) }
    create(:authorization_request, :registre_wallet, *traits, organization:, applicant:, wallet_service_identifier: identifier)
  end

  it 'finds the requests of every establishment of the SIREN that hold the identifier' do
    same_establishment = create_request(:submitted, organization:)
    other_establishment = create_request(:validated, organization: create(:organization, siret: '21920023500022'))

    expect(conflicts).to contain_exactly(same_establishment, other_establishment)
  end

  it 'leaves out drafts, other identifiers, other SIRENs and the request itself' do
    create_request(:draft, organization:)
    create_request(:submitted, organization:, identifier: 'autre-service')
    create_request(:submitted, organization: create(:organization, siret: '32816124500027'))

    expect(conflicts).to be_empty
  end

  context 'with a foreign organization, which has no SIREN' do
    let(:organization) { create(:organization, :foreign, extra_legal_entity_infos: {}) }

    it 'finds the requests of the same organization that hold the identifier' do
      same_organization = create_request(:submitted, organization:)

      expect(conflicts).to contain_exactly(same_organization)
    end

    it 'leaves out the requests of another foreign organization' do
      create_request(:submitted, organization: create(:organization, :foreign, legal_entity_id: '0000000121032683', extra_legal_entity_infos: {}))

      expect(conflicts).to be_empty
    end
  end
end
