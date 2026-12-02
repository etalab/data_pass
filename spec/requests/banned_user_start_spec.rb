RSpec.describe 'Banned user starting a request while still signed in' do
  let(:user) { create(:user) }

  before do
    sign_in(user)
    user.update!(banned_at: Time.zone.now, ban_reason: 'Usurpation')
  end

  shared_examples 'a banned user signed out' do
    it 'signs the user out and explains the ban' do
      subject

      expect(response).to redirect_to('/connexion')
      expect(flash[:error]['title']).to eq(I18n.t('sessions.authenticate_user.errors.banned'))

      get '/tableau-de-bord'

      expect(response).to redirect_to('/connexion')
    end
  end

  describe 'the definition page of the wallet registry' do
    subject { get '/demandes/registre_wallet/nouveau' }

    it_behaves_like 'a banned user signed out'
  end

  describe 'the introduction of the wallet registry' do
    subject { get '/formulaires/registre-wallet/demande/nouveau' }

    it_behaves_like 'a banned user signed out'
  end
end
