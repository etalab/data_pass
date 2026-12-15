RSpec.describe AddWalletIntendedUse do
  subject(:result) { described_class.call(authorization_request:, authorization_request_params:) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, fill_all_attributes: true) }
  let(:use) { authorization_request.wallet_intended_uses.first }
  let(:authorization_request_params) do
    ActionController::Parameters.new(wallet_intended_uses_attributes: { '0' => { id: use.id.to_s, name: 'Majorité' } })
  end

  it 'saves what was typed, adds an empty use, and opens it on its name' do
    expect(result).to be_success
    expect(authorization_request.reload.wallet_intended_uses.map(&:name)).to eq(['Majorité', nil])
    expect(result.opened_use).to eq(authorization_request.wallet_intended_uses.last)
    expect(result.focus).to eq('name')
  end

  context 'when the last use is still empty, after a double click' do
    before { authorization_request.wallet_intended_uses.build.save!(validate: false) }

    let(:empty_use) { authorization_request.wallet_intended_uses.last }

    it 'opens the empty use on its name instead of adding a second one' do
      expect { result }.not_to change(WalletRegistry::IntendedUse, :count)
      expect(result.opened_use).to eq(empty_use)
      expect(result.focus).to eq('name')
    end
  end

  context 'when the request already has the most uses a draft can hold' do
    before do
      (WalletRegistry::IntendedUse::MAX_PER_AUTHORIZATION_REQUEST - 1).times do |index|
        authorization_request.wallet_intended_uses.build(name: "Utilisation #{index}").save!(validate: false)
      end
    end

    it 'saves what was typed, adds no use, and says why' do
      expect { result }.not_to change(WalletRegistry::IntendedUse, :count)
      expect(use.reload.name).to eq('Majorité')
      expect(result.error_title).to eq('Une demande compte au plus 30 utilisations prévues : celle-ci n’a pas été ajoutée.')
    end
  end
end
