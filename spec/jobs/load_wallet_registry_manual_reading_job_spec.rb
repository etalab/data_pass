RSpec.describe LoadWalletRegistryManualReadingJob do
  it 'loads the manual reading of the rulebooks' do
    described_class.perform_now

    expect(WalletRegistry::Rulebook.available.pluck(:identifier)).to contain_exactly('pid', 'mdl')
  end
end
