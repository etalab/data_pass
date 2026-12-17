RSpec.describe WalletRegistry::ExecutiveCertification do
  let(:dirigeant) { create(:user) }
  let(:certification) { create(:wallet_registry_executive_certification, user: dirigeant, organization: dirigeant.current_organization) }

  it 'outlives the departure of the dirigeant from the organization' do
    dirigeant.organizations_users.find_by!(organization: certification.organization).destroy!

    expect(certification.reload).to be_persisted
  end

  it 'prevents the deletion of the certified user' do
    expect { certification.user.destroy }.to raise_error(ActiveRecord::DeleteRestrictionError)
  end

  it 'prevents the deletion of an event pointing to it' do
    create(:authorization_request_event, :executive_certification, entity: certification)

    expect { certification.destroy }.to raise_error(ActiveRecord::DeleteRestrictionError)
  end
end
