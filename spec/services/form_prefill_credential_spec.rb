RSpec.describe FormPrefillCredential do
  subject(:value) { described_class.fetch(:contact_given_name, placeholder: 'Jean') }

  let(:credential) { nil }
  let(:environment) { 'production' }

  before do
    allow(Rails.application.credentials).to receive(:[]).and_call_original
    allow(Rails.application.credentials).to receive(:[]).with(:contact_given_name).and_return(credential)
    allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new(environment))
    allow(Sentry).to receive(:capture_message)
  end

  context 'when the credential is filled in' do
    let(:credential) { 'Camille' }

    it { is_expected.to eq('Camille') }

    it 'reports nothing' do
      value

      expect(Sentry).not_to have_received(:capture_message)
    end
  end

  context 'when the credential is missing in production' do
    it { is_expected.to be_nil }

    it 'reports the missing key to Sentry' do
      value

      expect(Sentry).to have_received(:capture_message).with(a_string_including('contact_given_name'), level: :error)
    end
  end

  %w[test sandbox staging].each do |name|
    context "when the credential is missing in #{name}" do
      let(:environment) { name }

      it { is_expected.to eq('Jean') }

      it 'reports nothing' do
        value

        expect(Sentry).not_to have_received(:capture_message)
      end
    end
  end
end
