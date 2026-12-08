RSpec.describe WalletRegistry::IdentityVerification do
  subject(:verification) { described_class.new(authorization_request) }

  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, organization:, applicant:) }
  let(:applicant) { create(:user, current_organization: organization) }
  let(:verifier) { create(:user, :wallet_verifier) }

  def point(key)
    verification.points.find { |identity_point| identity_point.key == key }
  end

  describe '#points' do
    it 'lists points 1 to 6, 11 and 12 of annex I, in this order' do
      expect(verification.points.map(&:annex_number)).to eq([1, 2, 3, 4, 5, 6, 11, 12])
    end

    it 'leaves every point to verify until a choice is made' do
      expect(verification.points.map(&:state).uniq).to eq([:to_verify])
    end

    it 'gives the source of each value' do
      expect(verification.points.to_h { |identity_point| [identity_point.key, identity_point.source] }).to eq(
        legal_name: :sirene,
        service_name: :declared_with_proof,
        siren: :sirene,
        address: :sirene,
        website: :declared,
        country_code: :registry,
        public_sector: :public_sector_list,
        entitlement: :registry
      )
    end

    it 'reads the values frozen at submission' do
      expect(verification.points.to_h { |identity_point| [identity_point.key, identity_point.value] }).to include(
        legal_name: 'COMMUNE DE CLAMART',
        siren: '219200235',
        country_code: 'FR',
        public_sector: true,
        entitlement: 'Service_Provider'
      )
    end

    it 'shows the proof attached to the service name' do
      expect(point(:service_name).proof.filename.to_s).to eq('dummy.pdf')
    end

    context 'when the service name is not in Sirene and no proof is attached' do
      before { authorization_request.wallet_service_name_proof.purge }

      it { expect(point(:service_name)).to have_attributes(source: :declared, proof: nil) }
    end

    context 'when the service name is a Sirene trade name' do
      before { authorization_request.update!(wallet_service_name: 'Mairie') }

      it { expect(point(:service_name).source).to eq(:found_in_sirene) }
    end

    context 'when the establishment is not diffusible' do
      let(:organization) { create(:organization, siret: '12345678900023') }

      it 'flags the partial diffusion access for the name and the address' do
        expect([point(:legal_name).source, point(:address).source]).to eq(%i[sirene_partial sirene_partial])
      end
    end

    context 'without a declared website' do
      before { authorization_request.update!(wallet_website_url: nil) }

      it { expect(point(:website).value).to be_nil }
    end

    it 'uses the last choice of the verifier on a point' do
      create(:wallet_identity_check, authorization_request:, user: verifier, point: 'website', result: 'non_conforming', reason: 'Site injoignable')

      expect(point(:website)).to have_attributes(state: :non_conforming, check: have_attributes(reason: 'Site injoignable', user: verifier))
    end
  end

  describe '#summary' do
    it 'counts conforming, non conforming and to verify points' do
      create(:wallet_identity_check, authorization_request:, user: verifier, point: 'legal_name', result: 'conforming')
      create(:wallet_identity_check, authorization_request:, user: verifier, point: 'siren', result: 'conforming')
      create(:wallet_identity_check, authorization_request:, user: verifier, point: 'website', result: 'non_conforming', reason: 'Imite le site de la mairie')

      expect(verification.summary).to eq(conforming: 2, non_conforming: 1, to_verify: 5)
    end
  end

  describe '#registrable?' do
    def check_all(except: [])
      (WalletRegistry::IdentityCheck::POINTS - except).each do |point|
        create(:wallet_identity_check, authorization_request:, user: verifier, point:, result: 'conforming')
      end
    end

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

  describe '#remaining_points' do
    it 'lists the points that are not conforming yet, in annex order' do
      create(:wallet_identity_check, authorization_request:, user: verifier, point: 'legal_name', result: 'conforming')
      create(:wallet_identity_check, authorization_request:, user: verifier, point: 'website', result: 'non_conforming', reason: 'Site injoignable')

      expect(verification.remaining_points.map(&:key)).to eq(%i[service_name siren address website country_code public_sector entitlement])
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
