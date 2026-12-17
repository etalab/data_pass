RSpec.describe 'API: submission of a request to the wallet registry' do
  let(:owner) { create(:user, :developer, authorization_request_types: %w[registre_wallet]) }
  let(:application) { create(:oauth_application, owner:) }
  let(:token) { create(:access_token, application:, scopes: 'public read_authorizations submit_authorizations') }
  let(:headers) { { 'Authorization' => "Bearer #{token.token}" } }
  let(:organization) { create(:organization, siret:) }
  let(:applicant) { create(:user, current_organization: organization) }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :draft, fill_all_attributes: true, applicant:, organization:) }
  let(:params) { { consentement: { wallet_registration_policy_accepted: true, wallet_information_certified: true } } }

  before do
    create(:api_access_grant, oauth_application: application)
    create(:authorization_request_event, :create_by_api, authorization_request:)
  end

  before(:all) { Bullet.enable = false }
  after(:all) { Bullet.enable = true }

  def submit_request
    post "/api/v1/demandes/#{authorization_request.id}/soumettre", params:, headers:, as: :json
  end

  def errors
    response.parsed_body['errors']
  end

  context 'with a public organization' do
    let(:siret) { '21920023500014' }

    it 'submits the request' do
      submit_request

      expect(authorization_request.reload.state).to eq('submitted')
    end
  end

  context 'with a private company, whose executive cannot be recertified by ProConnect through the API' do
    let(:siret) { '32816124500027' }

    it 'refuses the submission and keeps the draft' do
      submit_request

      expect(response).to have_http_status(:unprocessable_content)
      expect(errors).to include(a_hash_including('title' => 'Demande invalide', 'detail' => 'La demande d’une entreprise est soumise par son dirigeant depuis DataPass, après une nouvelle vérification par ProConnect.'))
      expect(errors).to all(satisfy { |error| error.exclude?('source') })
      expect(authorization_request.reload.state).to eq('draft')
    end
  end

  context 'when the public sector of the organization is unknown' do
    let(:siret) { '21920023500014' }

    let(:organization) do
      create(:organization, siret:).tap do |organization|
        organization.update!(insee_payload: organization.insee_payload.deep_merge('etablissement' => { 'uniteLegale' => { 'categorieJuridiqueUniteLegale' => nil } }))
      end
    end

    it 'refuses the submission with the message alone' do
      submit_request

      expect(response).to have_http_status(:unprocessable_content)
      expect(errors.pluck('detail')).to include(a_string_starting_with('Nous n’avons pas encore pu récupérer les informations de votre organisation'))
      expect(authorization_request.reload.state).to eq('draft')
    end
  end
end
