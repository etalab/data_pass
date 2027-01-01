require 'rails_helper'

RSpec.describe WalletRegistryMailer do
  describe '#request_received' do
    subject(:mail) { described_class.with(authorization_request:).request_received }

    let(:applicant) { create(:user, given_name: 'Maëlle', family_name: 'Martin') }
    let(:authorization_request) { create(:authorization_request, :registre_wallet, state: 'submitted', applicant:, last_submitted_at: Time.zone.parse('2026-10-14 10:00')) }
    let(:formatted_id) { authorization_request.decorate.formatted_id }
    let(:body) { mail.text_part.decoded }

    it 'writes to the applicant about the request' do
      expect(mail.to).to eq([applicant.email])
      expect(mail.subject).to eq("Nous avons reçu votre demande d’enregistrement #{formatted_id}")
    end

    it 'tells when and for whom the request was submitted' do
      expect(body).to include(
        'Bonjour Maëlle Martin,',
        "Nous avons reçu le 14 octobre 2026 votre demande d’enregistrement #{formatted_id} au registre des parties utilisatrices du portefeuille européen.",
        "Elle a été soumise pour le compte de l’organisation #{authorization_request.organization.name}, pour son service « #{authorization_request.name} ».",
      )
    end

    context 'when ProConnect puts the family name in the given name too' do
      let(:applicant) { create(:user, given_name: 'Natalia BERTEL', family_name: 'BERTEL') }

      it 'greets the applicant with the family name once' do
        expect(body).to start_with('Bonjour Natalia Bertel,')
      end
    end

    context 'when INSEE withholds the name of a sole trader' do
      before do
        authorization_request.organization.insee_payload['etablissement']['uniteLegale'].merge!('categorieJuridiqueUniteLegale' => '1000', 'denominationUniteLegale' => nil, 'nomUniteLegale' => '[ND]', 'prenom1UniteLegale' => '[ND]')
      end

      it 'speaks of « votre organisation »' do
        expect(body).to include("Elle a été soumise pour le compte de votre organisation, pour son service « #{authorization_request.name} ».")
        expect(body).not_to include('[ND]')
      end
    end

    it 'announces the verification without a fixed delay' do
      expect(body).to include('Le registre la vérifie dans les meilleurs délais, puis vous écrit pour vous donner sa décision.')
      expect(body).not_to include('jours ouvrés')
    end

    it 'links to the request and gives the registry support address' do
      expect(body).to include(
        "Suivre votre demande : http://localhost:3000/demandes/#{authorization_request.id}",
        'Pour toute question, écrivez au support du registre : registre.portefeuille@data.gouv.fr.',
      )
    end
  end

  describe '#new_request_to_verify' do
    subject(:mail) { described_class.with(authorization_request:).new_request_to_verify }

    let(:organization) { create(:organization, siret: '21920023500014') }
    let(:applicant) { create(:user, given_name: 'Maëlle', family_name: 'Martin', email: 'maelle.martin@clamart.fr').tap { |user| user.add_to_organization(organization, current: true) } }
    let(:authorization_request) { create(:authorization_request, :registre_wallet, state: 'submitted', applicant:, organization:, last_submitted_at: Time.zone.parse('2026-10-14 10:00')) }
    let(:formatted_id) { authorization_request.decorate.formatted_id }
    let(:organization_name) { authorization_request.wallet_organization_name }
    let(:body) { mail.text_part&.decoded || mail.body.decoded }

    it 'names the organization in the subject' do
      expect(mail.subject).to eq("Demande d’enregistrement à vérifier : #{organization_name}")
    end

    it 'tells who submitted which request, when, for which organization and service' do
      expect(body).to include(
        'Bonjour,',
        "Maëlle Martin (maelle.martin@clamart.fr) a soumis le 14 octobre 2026 la demande d’enregistrement #{formatted_id} pour le compte de l’organisation #{organization_name} (SIREN 219200235), pour le service « #{authorization_request.name} ».",
        'L’équipe DataPass',
      )
    end

    context 'when INSEE withholds the name of the organization' do
      let(:organization) do
        create(:organization, siret: '21920023500014').tap do |org|
          org.insee_payload['etablissement']['uniteLegale']['denominationUniteLegale'] = '[ND]'
          org.save!
        end
      end

      it 'identifies it by its SIREN' do
        expect(mail.subject).to eq('Demande d’enregistrement à vérifier : SIREN 219200235')
        expect(body).to include('pour le compte de l’organisation de SIREN 219200235, pour le service')
        expect(body).not_to include('[ND]', 'votre organisation')
      end
    end

    it 'keeps the internal due date of five working days' do
      expect(body).to include('Date limite de réponse : 21 octobre 2026.')
    end

    it 'links to the request to verify' do
      expect(body).to include("Vérifier la demande : http://localhost:3000/verification/registre-wallet/#{authorization_request.id}\n")
    end
  end

  describe '#registration' do
    subject(:mail) { described_class.with(authorization_request:).registration }

    let(:applicant) { create(:user, given_name: 'Héloïse', family_name: 'Demandeuse Annexe') }
    let(:authorization_request) { create(:authorization_request, :registre_wallet, :validated, applicant:) }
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
        'Bonjour Héloïse Demandeuse Annexe,',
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

    let(:applicant) { create(:user, given_name: 'Héloïse', family_name: 'Demandeuse Annexe') }
    let(:authorization_request) { create(:authorization_request, :registre_wallet, :validated, applicant:) }
    let(:body) { mail.text_part&.decoded || mail.body.decoded }

    it 'goes to the data protection officer declared in the request' do
      expect(mail.to).to eq([authorization_request.delegue_protection_donnees_email])
    end

    it 'announces the role of the recipient in the subject' do
      expect(mail.subject).to eq('Vous êtes DPO d’un service inscrit au registre des parties utilisatrices du portefeuille européen')
    end

    it 'greets the data protection officer and names the applicant' do
      expect(body).to include(
        "Bonjour #{authorization_request.delegue_protection_donnees_given_name} #{authorization_request.delegue_protection_donnees_family_name},",
        "Héloïse Demandeuse Annexe (#{applicant.email}) a soumis cette demande",
        'Vos coordonnées ne sont pas publiées.',
      )
    end

    it 'does not link to the request, the officer may have no account' do
      expect(body).not_to include("/demandes/#{authorization_request.id}")
    end
  end
end
