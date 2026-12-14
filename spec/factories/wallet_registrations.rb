FactoryBot.define do
  factory :wallet_registration, parent: :authorization, class: 'WalletRegistration' do
    authorization_request_trait { :registre_wallet }
  end
end
