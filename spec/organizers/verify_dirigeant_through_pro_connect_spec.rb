RSpec.describe VerifyDirigeantThroughProConnect do
  subject(:verification) { described_class.call(user:, organization:, pro_connect_omniauth_payload:) }

  let(:user) { create(:user, external_id: 'sub-du-demandeur') }
  let(:organization) { user.current_organization }
  let(:organization_link) { user.organizations_users.find_by(organization:) }
  let(:certified_at) { 1.day.ago.change(usec: 0) }
  let(:uid) { 'sub-du-demandeur' }
  let(:siret) { organization.siret }
  let(:acr) { OmniAuth::Strategies::ProconnectDirigeant::DIRIGEANT_ACR_VALUE }
  let(:pro_connect_omniauth_payload) do
    { 'uid' => uid, 'extra' => { 'acr' => acr, 'raw_info' => { 'siret' => siret } } }
  end

  before { organization_link.update!(dirigeant_verified_at: certified_at) }

  it 'dates the certification again when ProConnect certifies the dirigeant' do
    expect(verification).to be_success
    expect(organization_link.reload.dirigeant_verified_at).to be > certified_at
  end

  context 'when ProConnect no longer certifies the dirigeant' do
    let(:acr) { 'eidas1-mfa' }

    it 'revokes the certification' do
      expect(verification.error).to eq(:acr_not_dirigeant)
      expect(organization_link.reload.dirigeant_verified_at).to be_nil
    end

    context 'when the answer concerns another ProConnect account' do
      let(:uid) { 'sub-d-un-autre-compte' }

      it 'keeps the certification and reports the account' do
        expect(verification.error).to eq(:identity_mismatch)
        expect(organization_link.reload.dirigeant_verified_at).to eq(certified_at)
      end
    end

    context 'when the answer concerns another company' do
      let(:siret) { '32816124500027' }

      it 'keeps the certification and reports the company' do
        expect(verification.error).to eq(:siret_outside_siren)
        expect(organization_link.reload.dirigeant_verified_at).to eq(certified_at)
      end
    end
  end
end
