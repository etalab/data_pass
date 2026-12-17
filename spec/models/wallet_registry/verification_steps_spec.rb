RSpec.describe WalletRegistry::VerificationSteps do
  it 'opens on the overview when no known step is asked for' do
    expect([nil, 'inconnue'].map { |step| described_class.new(step).current }).to eq(%i[overview overview])
  end

  it 'walks from the overview to the decision through every point' do
    walked = [described_class.new(nil)]
    walked << described_class.new(walked.last.following) while walked.last.following

    expect(walked.map(&:current)).to eq([:overview, *WalletRegistry::IdentityVerification::ANNEX_NUMBERS.keys, :decision])
  end

  it 'has no previous step before the overview' do
    expect(described_class.new(:overview).previous).to be_nil
  end

  it 'goes back to the neighbouring point' do
    expect(described_class.new('service_name').previous).to eq(:legal_name)
  end
end
