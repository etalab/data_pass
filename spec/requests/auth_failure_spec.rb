RSpec.describe 'GET /auth/failure' do
  it 'redirects to the sign in page with the failure message' do
    get '/auth/failure'

    expect(response).to redirect_to(connexion_path)

    follow_redirect!

    expect(response.body).to include(I18n.t('sessions.failure.title'))
  end

  it 'keeps the generic message for a failure that does not come from ProConnect' do
    get '/auth/failure', params: { message: 'invalid_id_token', strategy: 'proconnect' }
    follow_redirect!

    expect(response.body).to include(I18n.t('sessions.failure.title'))
    expect(response.body).not_to include(I18n.t('sessions.proconnect_level_required.title'))
  end
end
