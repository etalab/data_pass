FactoryBot.define do
  factory :wallet_identity_check, class: 'WalletRegistry::IdentityCheck' do
    authorization_request factory: %i[authorization_request registre_wallet submitted]
    user factory: %i[user wallet_verifier]
    point { 'website' }
    result { 'conforming' }
    fingerprint { WalletRegistry::IdentityVerification.new(authorization_request).point_for(point).fingerprint }

    trait :non_conforming do
      result { 'non_conforming' }
      reason { 'Le site imite celui de la mairie.' }
    end
  end
end
