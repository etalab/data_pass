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

  describe '#registration' do
    subject(:mail) { described_class.with(authorization_request:).registration }

    let(:authorization_request) { create(:authorization_request, :registre_wallet, :validated) }
    let(:applicant) { authorization_request.applicant }
    let(:formatted_id) { authorization_request.decorate.formatted_id }
    let(:body) { mail.text_part&.decoded || mail.body.decoded }

    it 'goes to the applicant' do
      expect(mail.to).to eq([applicant.email])
    end

    it 'announces the registration in the subject' do
      expect(mail.subject).to eq('Votre organisation est inscrite au registre des parties utilisatrices du portefeuille européen')
    end

    it 'names the request, the organization and the service' do
      expect(body).to include(
        "Bonjour #{applicant.full_name},",
        "Votre demande d’enregistrement #{formatted_id} est acceptée. L’organisation #{authorization_request.organization.name} est inscrite au registre des parties utilisatrices du portefeuille européen pour son service « Vélocité Libre-service ».",
      )
    end

    it 'says the certificates come later' do
      expect(body).to include('Vos certificats ne sont pas encore disponibles')
    end

    it 'links to the request and gives the support address' do
      expect(body).to include(
        "Consulter votre enregistrement : http://localhost:3000/demandes/#{authorization_request.id}",
        'écrivez au support du registre : registre.portefeuille@data.gouv.fr',
      )
    end
  end

  describe '#registration_to_data_protection_officer' do
    subject(:mail) { described_class.with(authorization_request:).registration_to_data_protection_officer }

    let(:authorization_request) { create(:authorization_request, :registre_wallet, :validated) }
    let(:applicant) { authorization_request.applicant }
    let(:body) { mail.text_part&.decoded || mail.body.decoded }

    it 'goes to the data protection officer declared in the request' do
      expect(mail.to).to eq([authorization_request.wallet_data_protection_officer_email])
    end

    it 'announces the role of the recipient in the subject' do
      expect(mail.subject).to eq('Vous êtes DPO d’un service inscrit au registre des parties utilisatrices du portefeuille européen')
    end

    it 'greets the data protection officer and names the applicant' do
      expect(body).to include(
        "Bonjour #{authorization_request.wallet_data_protection_officer_given_name} #{authorization_request.wallet_data_protection_officer_family_name},",
        "#{applicant.full_name} (#{applicant.email}) a soumis cette demande",
        'Vos coordonnées ne sont pas publiées.',
      )
    end

    it 'does not link to the request, the officer may have no account' do
      expect(body).not_to include("/demandes/#{authorization_request.id}")
    end
  end
end
