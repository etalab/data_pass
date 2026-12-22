FactoryBot.define do
  factory :wallet_registry_executive_certification, class: 'WalletRegistry::ExecutiveCertification' do
    user
    organization
    siren { organization.siret.first(9) }
    siret { organization.siret }
    sub { user.external_id || 'sub-du-dirigeant' }
    acr { OmniAuth::Strategies::ProconnectDirigeant::DIRIGEANT_ACR_VALUE }
    amr { %w[pwd mfa] }
    sequence(:pro_connect_session_id) { |n| "session-proconnect-#{n}" }
    identity_provider_id { 'fournisseur-d-identite' }
    authenticated_at { 1.minute.ago }
    certified_at { Time.zone.now }
  end
end
