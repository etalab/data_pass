RSpec.describe 'Header tagline on the wallet registry pages' do
  def tagline
    response.parsed_body.at_css('.fr-header__service-tagline').text.squish
  end

  before { sign_in(create(:user)) }

  it 'keeps the tagline of the wallet registry for a signed in user' do
    get '/formulaires/registre-wallet/demande/nouveau'

    expect(tagline).to eq('Habilitations et registre du portefeuille européen')
  end

  it 'keeps the usual tagline on the other forms' do
    get '/formulaires/api-entreprise/demande/nouveau'

    expect(tagline).to eq('Habilitations juridiques')
  end

  context 'when the applicant opens the history of a registry request' do
    let(:applicant) { create(:user) }
    let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, applicant:) }

    before do
      sign_in(applicant)
      get authorization_request_events_path(authorization_request)
    end

    it 'keeps the tagline of the wallet registry' do
      expect(tagline).to eq('Habilitations et registre du portefeuille européen')
    end
  end

  it 'shows the tagline of the wallet registry on the list of the requests to verify' do
    sign_in(create(:user, :wallet_verifier))

    get '/verification/registre-wallet'

    expect(tagline).to eq('Habilitations et registre du portefeuille européen')
  end

  it 'keeps the usual tagline on the history of an authorization request' do
    applicant = create(:user)
    authorization_request = create(:authorization_request, :api_entreprise, :submitted, applicant:)
    sign_in(applicant)

    get authorization_request_events_path(authorization_request)

    expect(tagline).to eq('Habilitations juridiques')
  end
end
