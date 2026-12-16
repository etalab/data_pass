class LoadWalletRegistryManualReadingJob < ApplicationJob
  def perform
    WalletRegistry::RulebookSources::ManualReading.import!
  end
end
