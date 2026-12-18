RSpec.describe AssignWalletOrganizationIdentifier, type: :interactor do
  subject(:assign) { described_class.call(authorization_request:) }

  let(:organization) { create(:organization, siret: '21920023500014') }

  context 'with a wallet registry request' do
    let(:authorization_request) { build(:authorization_request, :registre_wallet, organization:) }

    it 'gives the identifier of the organization in the registry' do
      assign

      expect(authorization_request.wallet_organization_identifier).to eq('FR-SIREN.sandbox.219200235')
    end

    it 'takes the SIREN from Sirene rather than from the SIRET of the organization' do
      authorization_request.organization = create(:organization, insee_payload: JSON.parse(Rails.root.join('spec/fixtures/insee/21920023500014.json').read))

      assign

      expect(authorization_request.wallet_organization_identifier).to eq('FR-SIREN.sandbox.219200235')
    end

    it 'falls back to the SIRET of the organization when Sirene is unavailable' do
      authorization_request.organization = create(:organization)

      assign

      expect(authorization_request.wallet_organization_identifier).to eq("FR-SIREN.sandbox.#{authorization_request.organization.siret.first(9)}")
    end

    it 'gives no identifier to an organization without SIRET' do
      authorization_request.organization = create(:organization, :foreign)

      assign

      expect(authorization_request.wallet_organization_identifier).to be_nil
    end

    it 'keeps the identifier already given, as for a resubmission after reopening' do
      authorization_request.wallet_organization_identifier = 'FR-SIREN.sandbox.111111111'

      assign

      expect(authorization_request.wallet_organization_identifier).to eq('FR-SIREN.sandbox.111111111')
    end
  end

  context 'with a request of another form' do
    let(:authorization_request) { build(:authorization_request, :api_entreprise, organization:) }

    it 'adds nothing to the request' do
      expect { assign }.not_to(change { authorization_request.data.keys })
    end
  end
end
