require 'rails_helper'

RSpec.describe WalletRegistryMailer do
  describe '#new_request_to_verify' do
    subject(:mail) { described_class.with(authorization_request:).new_request_to_verify }

    let(:authorization_request) { create(:authorization_request, :registre_wallet, state: 'submitted', last_submitted_at: Time.zone.parse('2026-10-14 10:00')) }
    let(:body) { mail.text_part&.decoded || mail.body.decoded }

    it 'names the request in the subject' do
      expect(mail.subject).to eq("[DataPass] Demande d’enregistrement #{authorization_request.decorate.formatted_id} à vérifier")
    end

    it 'gives the organization, the service and the due date' do
      expect(body).to include(
        "Organisation : #{authorization_request.organization.name}",
        "Service : #{authorization_request.name}",
        'Date limite de réponse : 21 octobre 2026',
      )
    end

    it 'links to the verification dashboard' do
      expect(body).to include('http://localhost:3000/verification/registre-wallet')
    end
  end
end
