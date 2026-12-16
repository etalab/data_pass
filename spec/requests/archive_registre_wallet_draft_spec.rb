RSpec.describe 'Deleting a wallet registry draft' do
  let(:user) { create(:user) }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :draft, applicant: user, organization: user.current_organization) }

  before { sign_in(user) }

  it 'archives the draft and goes back to the introduction, which says so' do
    post authorization_request_archive_index_path(authorization_request)
    follow_redirect!

    expect([authorization_request.reload.state, request.path]).to eq(['archived', authorization_request_form_introduction_path(form_uid: 'registre-wallet')])
    expect(response.parsed_body.at_css('#flash-alerts').text).to include('a été supprimée avec succès')
  end
end
