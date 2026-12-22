RSpec.describe AssignProConnectDirigeantVerification do
  subject(:assign) { described_class.call(organization:, pro_connect_omniauth_payload: payload) }

  let(:user) { create(:user) }
  let(:organization) { user.current_organization }
  let(:siren) { organization.siret.first(9) }
  let(:acr) { OmniAuth::Strategies::ProconnectDirigeant::DIRIGEANT_ACR_VALUE }
  let(:payload) do
    {
      'uid' => user.external_id,
      'extra' => { 'acr' => acr, 'amr' => %w[pwd mfa], 'raw_info' => { 'siret' => "#{siren}00099" } }
    }
  end

  it 'describes the verification' do
    freeze_time do
      expect(assign.verification).to eq(
        siren:,
        siret: "#{siren}00099",
        sub: user.external_id,
        acr:,
        amr: %w[pwd mfa],
        verified_at: Time.zone.now,
        pro_connect_session_id: nil,
        identity_provider_id: nil,
        authenticated_at: nil
      )
    end
  end

  context 'when ProConnect describes its session' do
    let(:authenticated_at) { Time.zone.local(2026, 12, 16, 9, 30) }
    let(:payload) do
      {
        'uid' => user.external_id,
        'extra' => {
          'acr' => acr,
          'sid' => 'session-proconnect-42',
          'auth_time' => authenticated_at.to_i,
          'raw_info' => { 'siret' => "#{siren}00099", 'idp_id' => 'fournisseur-dirigeant' }
        }
      }
    end

    it 'keeps what identifies the ProConnect connection' do
      expect(assign.verification).to include(
        pro_connect_session_id: 'session-proconnect-42',
        identity_provider_id: 'fournisseur-dirigeant',
        authenticated_at:
      )
    end
  end

  it 'persists nothing' do
    expect { assign }.not_to(change { [user.reload.updated_at, organization.reload.updated_at] })
  end
end
