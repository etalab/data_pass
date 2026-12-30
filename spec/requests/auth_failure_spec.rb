RSpec.describe 'GET /auth/failure' do
  it 'redirects to the sign in page with the failure message' do
    get '/auth/failure'

    expect(response).to redirect_to(connexion_path)

    follow_redirect!

    expect(response.body).to include(I18n.t('sessions.failure.title'))
  end

  it 'explains the required level when ProConnect refuses the sign in' do
    get '/auth/failure', params: { message: 'proconnect_refusal', strategy: 'proconnect' }
    follow_redirect!

    expect(response.body).to include(I18n.t('sessions.proconnect_level_required.title'))
    expect(response.body).not_to include(I18n.t('sessions.failure.title'))
  end

  {
    'a ProConnect return rejected by DataPass' => { message: 'invalid_id_token', strategy: 'proconnect' },
    'a ProConnect outage' => { message: 'proconnect_error', strategy: 'proconnect' },
    'a refusal of another strategy' => { message: 'proconnect_refusal', strategy: 'mon_compte_pro' }
  }.each do |failure, params|
    it "keeps the generic message for #{failure}" do
      get('/auth/failure', params:)
      follow_redirect!

      expect(response.body).to include(I18n.t('sessions.failure.title'))
      expect(response.body).not_to include(I18n.t('sessions.proconnect_level_required.title'))
    end
  end
end
