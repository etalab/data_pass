RSpec.describe RecordWalletIdentityCheck do
  let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted) }
  let(:verifier) { create(:user, :wallet_verifier) }

  def reloaded
    AuthorizationRequest.find(authorization_request.id)
  end

  def point(key)
    WalletRegistry::IdentityVerification.new(reloaded).points.find { |identity_point| identity_point.key == key }
  end

  def classify(key, result: 'conforming', reason: nil, fingerprint: point(key).fingerprint)
    described_class.call(authorization_request: reloaded, user: verifier, identity_check_params: { point: key.to_s, result:, reason:, fingerprint: })
  end

  def change(**attributes)
    request = reloaded
    request.assign_attributes(attributes)
    request.save!(validate: false)
  end

  def resubmit(**attributes)
    travel 1.hour
    change(state: 'submitted', last_submitted_at: Time.current, **attributes)
  end

  before { change(wallet_website_url: 'https://seen.example.fr') }

  describe 'a choice made from a page rendered earlier' do
    let!(:displayed_fingerprint) { point(:website).fingerprint }

    before do
      change(state: 'changes_requested')
      resubmit(wallet_website_url: 'https://never-seen.example.fr')
    end

    it 'is refused, and records nothing' do
      outcome = classify(:website, fingerprint: displayed_fingerprint)

      expect(outcome).to be_failure
      expect(outcome.wallet_identity_check.errors.details[:result]).to include(error: :value_changed_since_display)
      expect(reloaded.wallet_identity_checks).to be_empty
    end

    it 'comes back with no choice selected, so the verifier can choose again' do
      expect(classify(:website, fingerprint: displayed_fingerprint).wallet_identity_check.result).to be_nil
    end
  end

  it 'refuses a choice that does not say what was displayed' do
    expect(classify(:website, fingerprint: nil)).to be_failure
  end

  describe 'during a correction' do
    before do
      classify(:website)
      change(state: 'changes_requested')
    end

    it 'keeps the result while the value is untouched' do
      expect(point(:website).state).to eq(:conforming)
    end

    it 'drops the result as soon as the applicant edits the value' do
      change(wallet_website_url: 'https://being-typed.example.fr')

      expect(point(:website).state).to eq(:to_verify)
    end
  end

  describe 'after a resubmission' do
    it 'keeps a conforming point whose value did not change' do
      classify(:siren)
      resubmit

      expect(point(:siren).state).to eq(:conforming)
    end

    it 'keeps a non conforming point whose value did not change, with its reason' do
      classify(:siren, result: 'non_conforming', reason: 'Organisation radiée')
      resubmit

      expect(point(:siren)).to have_attributes(state: :non_conforming, check: have_attributes(reason: 'Organisation radiée'))
    end

    it 'always asks to check the website again, since its content may have changed' do
      classify(:website)
      resubmit

      expect(point(:website).state).to eq(:to_verify)
    end

    it 'asks to check the service name again when its name changed' do
      classify(:service_name)
      resubmit(wallet_service_name: 'Un tout autre service')

      expect(point(:service_name).state).to eq(:to_verify)
    end

    it 'asks to check the service name again when the declared website changed' do
      classify(:service_name)
      resubmit(wallet_website_url: 'https://other.example.fr')

      expect(point(:service_name).state).to eq(:to_verify)
    end

    it 'asks to check the service name again when the proof was replaced' do
      classify(:service_name)
      reloaded.wallet_service_name_proof.each(&:purge)
      request = reloaded
      request.wallet_service_name_proof.attach(io: StringIO.new('%PDF-1.4 another proof'), filename: 'dummy.pdf', content_type: 'application/pdf')
      request.save!(validate: false)
      resubmit

      expect(point(:service_name).state).to eq(:to_verify)
    end
  end
end
