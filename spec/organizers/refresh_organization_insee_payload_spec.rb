RSpec.describe RefreshOrganizationINSEEPayload do
  subject(:refresh) { described_class.call(organization:) }

  let(:organization) { create(:organization, siret: '21920023500014').tap { |org| org.update!(insee_payload: nil) } }
  let!(:pending_draft) { create(:authorization_request, :registre_wallet, organization:) }

  before do
    mock_insee_authentication
    stub_request(:get, %r{^https://api.insee.fr/api-sirene/prive/3.11/siret/21920023500014}).to_return(
      status: 200,
      headers: { 'Content-Type' => 'application/json' },
      body: insee_sirene_api_etablissement_valid_payload(siret: '21920023500014', full: true).to_json
    )
  end

  it 'saves the INSEE payload on the organization' do
    refresh

    expect(organization.reload).to have_attributes(insee_payload: be_present, last_insee_payload_updated_at: be_within(1.minute).of(Time.zone.now))
  end

  it 'copies the identity into the drafts that were waiting for it' do
    expect { refresh }.to change { pending_draft.reload.identity_source }.from('sirene_pending').to('sirene')
  end

  context 'with a draft of another organization waiting for its identity' do
    let(:other_draft) do
      other_organization = create(:organization, siret: '21920023500022').tap { |org| org.update!(insee_payload: nil) }
      create(:authorization_request, :registre_wallet, organization: other_organization)
    end

    it 'leaves it waiting' do
      expect { refresh }.not_to change { other_draft.reload.identity_source }
    end
  end

  context 'with a submitted request waiting for its identity' do
    let(:submitted_request) { create(:authorization_request, :registre_wallet, :submitted, organization:) }

    before { submitted_request.update_column(:data, submitted_request.data.merge('identity_source' => 'sirene_pending')) }

    it 'keeps the copy made at submission' do
      expect { refresh }.not_to change { submitted_request.reload.identity_source }
    end
  end
end
