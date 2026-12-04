RSpec.describe RefreshOrganizationINSEEPayload do
  subject(:refresh) { described_class.call(organization:) }

  let(:organization) { create(:organization, siret: '21920023500014').tap { |org| org.update!(insee_payload: nil) } }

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
end
