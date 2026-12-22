RSpec.describe WalletRegistry::RequestVerification do
  subject(:verification) { described_class.new(authorization_request) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, organization:, applicant:) }
  let(:applicant) { create(:user, current_organization: organization) }
  let(:verifier) { create(:user, :wallet_verifier) }

  def check_all(except: [])
    (WalletRegistry::IdentityCheck::POINTS - except).each do |point|
      create(:wallet_identity_check, authorization_request:, user: verifier, point:, result: 'conforming')
    end
  end

  describe '#registrable?' do
    it 'refuses while a point is to verify' do
      check_all(except: %w[website])

      expect(verification).not_to be_registrable
    end

    it 'refuses while a point is non conforming' do
      check_all(except: %w[website])
      create(:wallet_identity_check, authorization_request:, user: verifier, point: 'website', result: 'non_conforming', reason: 'Site injoignable')

      expect(verification).not_to be_registrable
    end

    it 'accepts once every point is conforming' do
      check_all

      expect(verification).to be_registrable
    end

    context 'when a decision was made' do
      before do
        check_all
        authorization_request.update!(state: 'validated')
      end

      it { expect(verification).not_to be_registrable }
    end
  end

  describe '#editable?' do
    it { expect(verification).to be_editable }

    context 'when a decision was made' do
      before { authorization_request.update!(state: 'validated') }

      it { expect(verification).not_to be_editable }
    end
  end
end
