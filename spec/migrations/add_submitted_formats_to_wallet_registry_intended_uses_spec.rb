require 'rails_helper'
require Rails.root.join('db/migrate/20261217100002_add_submitted_formats_to_wallet_registry_intended_uses.rb')

RSpec.describe AddSubmittedFormatsToWalletRegistryIntendedUses do
  def migrate(direction)
    ActiveRecord::Migration.suppress_messages { described_class.new.migrate(direction) }
  end

  def requested_rulebook_of(authorization_request)
    WalletRegistry::IntendedUseRulebook.find_by!(intended_use: authorization_request.wallet_intended_uses.first)
  end

  before do
    migrate(:down)
    [WalletRegistry::IntendedUseRulebook, WalletRegistry::IntendedUseClaim].each(&:reset_column_information)
  end

  after { [WalletRegistry::IntendedUseRulebook, WalletRegistry::IntendedUseClaim].each(&:reset_column_information) }

  it 'copies the formats and paths of the requests already submitted' do
    authorization_request = create(:authorization_request, :registre_wallet, :submitted, fill_all_attributes: true, last_submitted_at: 2.days.ago)

    migrate(:up)
    [WalletRegistry::IntendedUseRulebook, WalletRegistry::IntendedUseClaim].each(&:reset_column_information)

    requested_rulebook = requested_rulebook_of(authorization_request)
    expect(requested_rulebook).to have_attributes(mdoc_doctype: 'org.iso.18013.5.1.mDL', formats_copied_at: be_present)
    expect(requested_rulebook.requested_claims.first.mdoc_path).to eq(%w[org.iso.18013.5.1 age_over_18])
  end

  it 'leaves the drafts on the catalog' do
    authorization_request = create(:authorization_request, :registre_wallet, :draft, fill_all_attributes: true)

    migrate(:up)
    [WalletRegistry::IntendedUseRulebook, WalletRegistry::IntendedUseClaim].each(&:reset_column_information)

    expect(requested_rulebook_of(authorization_request).formats_copied_at).to be_nil
  end
end
