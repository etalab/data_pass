RSpec.describe WalletRegistry::IntendedUseClaim do
  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:requested_rulebook) { authorization_request.wallet_intended_uses.first.requested_rulebooks.first }
  let(:pid) { WalletRegistry::Rulebook.available.find_by!(identifier: 'pid') }

  it 'accepts a data of the requested attestation' do
    claim = described_class.new(intended_use_rulebook: requested_rulebook, rulebook_claim: requested_rulebook.rulebook.claims.first)

    expect(claim).to be_valid
  end

  it 'refuses a data of another attestation' do
    claim = described_class.new(intended_use_rulebook: requested_rulebook, rulebook_claim: pid.claims.first)

    expect(claim).not_to be_valid
    expect(claim.errors.of_kind?(:rulebook_claim, :other_rulebook)).to be(true)
  end
end
