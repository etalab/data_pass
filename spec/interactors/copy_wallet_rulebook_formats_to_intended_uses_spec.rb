RSpec.describe CopyWalletRulebookFormatsToIntendedUses, type: :interactor do
  subject(:copy) do
    described_class.call(authorization_request:)
    authorization_request.save!
    authorization_request.reload
  end

  let(:authorization_request) { create(:authorization_request, :registre_wallet, :draft, fill_all_attributes: true) }
  let(:mdl) { WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl') }
  let(:age_over_18) { mdl.claims.find_by!(identifier: 'age_over_18') }

  def credentials
    WalletRegistry::IntendedUse.find(authorization_request.wallet_intended_uses.first.id).credentials
  end

  def change_catalog
    mdl.update!(format_mdoc_doctype: 'org.iso.18013.5.1.mDL.v2')
    age_over_18.update!(mdoc_path: %w[org.iso.18013.5.1 age_over_18_v2])
  end

  it 'keeps the published credentials as they were at submission, whatever the catalog becomes' do
    copy
    submitted_credentials = credentials

    change_catalog

    expect(credentials).to eq(submitted_credentials)
  end

  it 'copies the catalog again at the next submission' do
    copy
    change_catalog

    described_class.call(authorization_request:)
    authorization_request.save!

    expect(credentials).to include(hash_including('meta' => { 'doctype_value' => 'org.iso.18013.5.1.mDL.v2' }, 'claims' => [{ 'path' => %w[org.iso.18013.5.1 age_over_18_v2] }]))
  end

  it 'leaves a draft on the catalog' do
    change_catalog

    expect(credentials).to include(hash_including('meta' => { 'doctype_value' => 'org.iso.18013.5.1.mDL.v2' }))
  end

  context 'with a request of another form' do
    let(:authorization_request) { create(:authorization_request, :api_entreprise, :draft, fill_all_attributes: true) }

    it { expect(described_class.call(authorization_request:)).to be_success }
  end
end
