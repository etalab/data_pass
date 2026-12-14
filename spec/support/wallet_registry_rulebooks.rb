RSpec.configure do |config|
  config.before(:all) do
    WalletRegistry::RulebookSources::ManualReading.import! unless WalletRegistry::Rulebook.exists?
  end
end
