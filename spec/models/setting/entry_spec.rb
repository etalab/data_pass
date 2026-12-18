RSpec.describe Setting::Entry do
  before { Setting.invalidate_cache! }

  describe '#source' do
    subject(:source) { described_class.new(:insee_password).source }

    before do
      allow(ENV).to receive(:[]).and_call_original
      allow(Rails.application.credentials).to receive(:dig).and_call_original
      allow(Rails.application.credentials).to receive(:dig).with(:insee_password).and_return(nil)
    end

    it { is_expected.to eq(:default) }

    context 'when the credentials answer' do
      before { allow(Rails.application.credentials).to receive(:dig).with(:insee_password).and_return('from_credentials') }

      it { is_expected.to eq(:credential) }

      context 'when the environment answers too' do
        before { allow(ENV).to receive(:[]).with('INSEE_PASSWORD').and_return('from_env') }

        it { is_expected.to eq(:environment) }

        context 'when the database answers too' do
          before { Setting.set(:insee_password, 'from_database') }

          it { is_expected.to eq(:database) }

          it 'goes back to the environment once the override is removed' do
            Setting.unset(:insee_password)

            expect(source).to eq(:environment)
          end
        end
      end
    end
  end

  describe '#readable?' do
    it 'is false when the stored value cannot be read by the type of the setting' do
      Setting.set(:insee_calls_per_minute, 'beaucoup')

      entry = described_class.new(:insee_calls_per_minute)

      expect(entry).not_to be_readable
      expect(entry.value).to be_nil
    end

    it 'is true otherwise' do
      Setting.set(:insee_calls_per_minute, '100')

      expect(described_class.new(:insee_calls_per_minute)).to be_readable
    end
  end

  describe '#displayed_value' do
    it 'shows only the beginning of a long secret' do
      Setting.set(:insee_password, 'abcdefghijklmnop')

      expect(described_class.new(:insee_password).displayed_value).to eq('abcd…')
    end

    it 'shows no more than a third of a short secret' do
      Setting.set(:insee_password, 'abcdefgh')

      expect(described_class.new(:insee_password).displayed_value).to eq('ab…')
    end

    it 'shows nothing of a secret too short to give a part away' do
      Setting.set(:insee_password, 'ab')

      expect(described_class.new(:insee_password).displayed_value).to eq('…')
    end

    it 'is empty when the secret is not set anywhere' do
      allow(Rails.application.credentials).to receive(:dig).and_return(nil)

      expect(described_class.new(:insee_password).displayed_value).to be_nil
    end

    it 'shows a value that is not a secret in full' do
      Setting.set(:piste_api_name, 'CaptchEtat v3')

      expect(described_class.new(:piste_api_name).displayed_value).to eq('CaptchEtat v3')
    end

    it 'shows a duration in seconds' do
      expect(described_class.new(:insee_calls_pause_duration).displayed_value).to eq('3600')
    end

    it 'shows a list separated by commas' do
      Setting.set(:insee_skipped_identifiers, %w[130007669 130025265])

      expect(described_class.new(:insee_skipped_identifiers).displayed_value).to eq('130007669,130025265')
    end
  end

  describe '#editable?' do
    it 'is false for a setting kept to the console' do
      expect(described_class.new(:proconnect_id_token_signature_check)).not_to be_editable
    end

    it 'is true otherwise' do
      expect(described_class.new(:insee_password)).to be_editable
    end
  end

  describe 'the declaration of secrets' do
    it 'makes every setting read from the credentials say whether it is a secret' do
      undecided = Setting::DEFINITIONS.select { |_key, definition| definition.key?(:credential) && !definition.key?(:secret) }

      expect(undecided.keys).to be_empty
    end
  end
end
