RSpec.describe Seeds::Sandbox do
  subject(:loader) { described_class.new(directory:, output:) }

  let(:directory) { Pathname.new(Dir.mktmpdir) }
  let(:output) { StringIO.new }

  before do
    write_script('a-premier.rb', "File.write(File.join(__dir__, 'a-premier.done'), '')")
    write_script('b-casse.rb', "raise 'données introuvables'")
    write_script('c-dernier.rb', "File.write(File.join(__dir__, 'c-dernier.done'), '')")
    allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new(environment))
  end

  after { FileUtils.remove_entry(directory) }

  def write_script(name, content)
    directory.join(name).write(content)
  end

  def executed_scripts
    directory.glob('*.done').map { |marker| marker.basename('.done').to_s }
  end

  %w[development sandbox].each do |enabled_environment|
    context "when running in #{enabled_environment}" do
      let(:environment) { enabled_environment }

      it 'runs the scripts following a failing one' do
        loader.perform

        expect(executed_scripts).to contain_exactly('a-premier', 'c-dernier')
      end

      it 'reports the failing script with its error' do
        loader.perform

        expect(output.string).to include('b-casse.rb', 'données introuvables')
      end
    end
  end

  %w[test staging production].each do |disabled_environment|
    context "when running in #{disabled_environment}" do
      let(:environment) { disabled_environment }

      it 'runs no script' do
        loader.perform

        expect(executed_scripts).to be_empty
      end
    end
  end

  context 'with a script that does not compile' do
    let(:environment) { 'sandbox' }

    before { write_script('b-casse.rb', 'def incomplet(') }

    it 'still runs the following scripts' do
      loader.perform

      expect(executed_scripts).to contain_exactly('a-premier', 'c-dernier')
    end
  end

  context 'with scripts named out of order' do
    let(:environment) { 'sandbox' }
    let(:order_file) { directory.join('order.log') }

    before do
      directory.glob('*.rb').each(&:delete)
      %w[dpp-300 dpp-12 dpp-206].each do |name|
        write_script("#{name}.rb", "File.open(File.join(__dir__, 'order.log'), 'a') { |file| file.puts '#{name}' }")
      end
    end

    it 'runs them in alphabetical order' do
      loader.perform

      expect(order_file.readlines(chomp: true)).to eq(%w[dpp-12 dpp-206 dpp-300])
    end
  end
end
