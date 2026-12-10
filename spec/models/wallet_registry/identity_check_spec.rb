RSpec.describe WalletRegistry::IdentityCheck do
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted) }
  let(:verifier) { create(:user, :wallet_verifier) }

  def check(point:, result:, reason: nil)
    described_class.new(authorization_request:, user: verifier, point:, result:, reason:)
  end

  describe 'reason of a non conforming point' do
    it 'rejects a non conforming point without a reason' do
      identity_check = check(point: 'website', result: 'non_conforming', reason: '  ')

      expect(identity_check).not_to be_valid
      expect(identity_check.errors.details[:reason]).to include(error: :blank)
    end

    it 'accepts a non conforming point with a reason' do
      expect(check(point: 'website', result: 'non_conforming', reason: 'Le site imite celui de la mairie.')).to be_valid
    end

    it 'forgets the reason of a conforming point' do
      identity_check = check(point: 'website', result: 'conforming', reason: 'Un ancien motif')
      identity_check.validate

      expect(identity_check.reason).to be_nil
    end
  end

  describe 'request still under verification' do
    it 'rejects a choice on a request already decided' do
      authorization_request.update!(state: 'validated')

      identity_check = check(point: 'website', result: 'conforming')

      expect(identity_check).not_to be_valid
      expect(identity_check.errors.details[:authorization_request]).to include(error: :wallet_verification_closed)
    end
  end

  describe '.latest_by_point' do
    it 'keeps the last choice of each point' do
      check(point: 'website', result: 'non_conforming', reason: 'Site injoignable').save!
      travel 1.minute
      last_website_check = check(point: 'website', result: 'conforming').tap(&:save!)
      legal_name_check = check(point: 'legal_name', result: 'conforming').tap(&:save!)

      expect(described_class.latest_by_point(authorization_request)).to eq(
        'website' => last_website_check,
        'legal_name' => legal_name_check
      )
    end

    it 'forgets the choices made before the last submission, which checked values since corrected' do
      check(point: 'website', result: 'conforming').save!
      travel 1.minute
      authorization_request.update!(last_submitted_at: Time.zone.now)
      travel 1.minute
      legal_name_check = check(point: 'legal_name', result: 'conforming').tap(&:save!)

      expect(described_class.latest_by_point(authorization_request)).to eq('legal_name' => legal_name_check)
    end
  end
end
