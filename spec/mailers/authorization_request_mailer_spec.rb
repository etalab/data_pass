require 'rails_helper'

RSpec.describe AuthorizationRequestMailer do
  describe 'html part derived from the text template' do
    subject(:mail) do
      described_class.with(
        authorization_request:
      ).approve
    end

    %i[annuaire_des_entreprises hubee_cert_dc api_r2p_sandbox france_connect api_entreprise].each do |kind|
      context "with #{kind}" do
        let(:authorization_request) { create(:authorization_request, kind, :validated) }

        it_behaves_like 'a mail whose html part mirrors its text part'
      end
    end
  end

  describe '#approve' do
    subject(:mail) do
      described_class.with(
        authorization_request:
      ).approve
    end

    let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated) }

    it 'sends the email to the applicant' do
      expect(mail.to).to eq([authorization_request.applicant.email])
    end

    it 'renders valid template' do
      expect(decoded_text_body(mail)).to match('a été validée')
    end

    it 'does not include the unsubscribe footer' do
      expect(decoded_text_body(mail)).not_to match('/compte#notifications-section')
    end

    it 'names the validated request and the authorization it gave rise to in the subject' do
      expect(mail.subject).to eq("Votre demande #{authorization_request.formatted_id} a été validée : habilitation #{authorization_request.latest_authorization.formatted_id} délivrée")
    end

    it 'links the text and html parts to the delivered authorization' do
      authorization = authorization_request.latest_authorization

      expect([decoded_text_body(mail), decoded_html_body(mail)]).to all(include("elle a donné lieu à l’habilitation #{authorization.formatted_id}", "/habilitations/#{authorization.id}"))
    end

    describe 'custom emails' do
      describe 'HubEE CertDC' do
        let(:authorization_request) { create(:authorization_request, :hubee_cert_dc, :validated) }

        it 'renders valid custom template' do
          expect(decoded_text_body(mail)).to match('Portail HubEE')
        end
      end

      describe 'HubEE DILA' do
        let(:authorization_request) { create(:authorization_request, :hubee_dila, :validated) }

        it 'renders valid custom template' do
          expect(decoded_text_body(mail)).to match('Portail HubEE')
        end
      end

      describe 'API R2P sandbox' do
        let(:authorization_request) { create(:authorization_request, :api_r2p_sandbox, :validated) }

        it 'renders valid custom template' do
          expect(decoded_text_body(mail)).to match('DGFiP')
        end
      end

      describe 'annuaire des entreprises' do
        let(:authorization_request) { create(:authorization_request, :annuaire_des_entreprises, :validated) }

        it 'renders valid custom template' do
          expect(decoded_text_body(mail)).to match('espace agent')
        end

        it 'names the delivered authorization in both parts' do
          expect([decoded_text_body(mail), decoded_html_body(mail)]).to all(include("elle a donné lieu à l’habilitation #{authorization_request.latest_authorization.formatted_id}"))
        end
      end

      %i[france_connect pro_connect_service_provider pro_connect_identity_provider api_pro_sante_connect api_ingres api_particulier_demarche_numerique api_r2p_sandbox].each do |kind|
        describe "#{kind} custom template" do
          let(:authorization_request) { create(:authorization_request, kind, :validated) }

          it 'names the delivered authorization and links to it' do
            authorization = authorization_request.latest_authorization

            expect(decoded_text_body(mail)).to include("l’habilitation #{authorization.formatted_id}", "/habilitations/#{authorization.id}")
          end
        end
      end

      %i[hubee_cert_dc hubee_dila].each do |kind|
        describe "#{kind} custom template" do
          let(:authorization_request) { create(:authorization_request, kind, :validated) }

          it 'includes the instructor message when there is one' do
            authorization_request.latest_authorization.update!(message: 'Bienvenue')

            expect(decoded_text_body(mail)).to include("Message associé à la validation de votre demande :\nBienvenue")
          end

          it 'leaves out the message section when the instructor wrote none' do
            authorization_request.latest_authorization.update!(message: nil)

            expect(decoded_text_body(mail)).not_to include('Message associé à la validation de votre demande')
          end
        end
      end

      describe 'FranceConnect' do
        let(:authorization_request) { create(:authorization_request, :france_connect, :validated) }

        it 'renders valid custom template for new habilitation' do
          text = decoded_text_body(mail)
          expect(text).to match("Votre demande a été validée : elle a donné lieu à l’habilitation #{authorization_request.latest_authorization.formatted_id}")
          expect(text).to match('Le demandeur et le responsable technique ont accès à un service dédié sur l\'espace partenaires FranceConnect')
          expect(text).to match('espace.partenaires.franceconnect.gouv.fr')
        end
      end
    end

    it_behaves_like 'a mail whose html part mirrors its text part'
  end

  describe '#refuse' do
    subject(:mail) do
      described_class.with(
        authorization_request:
      ).refuse
    end

    let(:authorization_request) { create(:authorization_request, :api_entreprise, :refused) }

    it 'sends the email to the applicant' do
      expect(mail.to).to eq([authorization_request.applicant.email])
    end

    it 'renders valid template, with denial reason' do
      text = decoded_text_body(mail)
      expect(text).to match('a été refusée')
      expect(text).to match(authorization_request.denial.reason)
    end

    it 'names the refused request by its number in the subject' do
      expect(mail.subject).to eq("Votre demande #{authorization_request.formatted_id} a été refusée")
    end

    it 'speaks of the refused request, not of an authorization' do
      expect(decoded_text_body(mail)).to include("Votre demande « #{authorization_request.name} » (numéro #{authorization_request.formatted_id}) a été refusée", 'consulter votre demande')
    end

    it_behaves_like 'a mail whose html part mirrors its text part'
  end

  describe '#revoke' do
    subject(:mail) do
      described_class.with(
        authorization_request:
      ).revoke
    end

    let(:authorization_request) { create(:authorization_request, :api_entreprise, :revoked) }

    it 'sends the email to the applicant' do
      expect(mail.to).to eq([authorization_request.applicant.email])
    end

    it 'renders valid template' do
      expect(decoded_text_body(mail)).to match('a été révoquée')
    end

    it 'names the revoked authorization in the subject and links to it' do
      authorization = authorization_request.latest_authorization

      expect(mail.subject).to eq("Votre habilitation #{authorization.formatted_id} a été révoquée")
      expect([decoded_text_body(mail), decoded_html_body(mail)]).to all(include("Votre habilitation « #{authorization_request.name} » (numéro #{authorization.formatted_id}) a été révoquée", "/habilitations/#{authorization.id}"))
    end

    it 'renders HTML part' do
      html = decoded_html_body(mail)
      expect(html).to be_present
      expect(html).to match('révoquée')
    end

    it_behaves_like 'a mail whose html part mirrors its text part'

    context 'when an instructor revokes one authorization while a more recent one stays active' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated) }
      let!(:revoked_authorization) { authorization_request.latest_authorization }
      let!(:active_authorization) { create(:authorization, request: authorization_request, applicant: authorization_request.applicant, data: authorization_request.data) }

      before do
        create(:revocation_of_authorization, authorization_request:, authorization: revoked_authorization)
        revoked_authorization.update!(state: 'revoked')
      end

      it 'names the revoked authorization, not the most recent one' do
        expect(mail.subject).to eq("Votre habilitation #{revoked_authorization.formatted_id} a été révoquée")
        expect(decoded_text_body(mail)).to include("(numéro #{revoked_authorization.formatted_id})", "/habilitations/#{revoked_authorization.id}")
        expect(decoded_text_body(mail)).not_to include(active_authorization.formatted_id)
      end
    end
  end

  describe '#changes_requested' do
    subject(:mail) do
      described_class.with(
        authorization_request:
      ).request_changes
    end

    let(:authorization_request) { create(:authorization_request, :api_entreprise, :changes_requested) }

    it 'sends the email to the applicant' do
      expect(mail.to).to eq([authorization_request.applicant.email])
    end

    it 'renders valid template, with modification request reason' do
      text = decoded_text_body(mail)
      expect(text).to match('des modifications')
      expect(text).to match(authorization_request.modification_request.reason)
    end

    it 'names the request to modify by its number in the subject' do
      expect(mail.subject).to eq("Votre demande #{authorization_request.formatted_id} requiert des modifications")
    end

    it 'speaks of the request to modify, not of an authorization' do
      expect(decoded_text_body(mail)).to include("Votre demande « #{authorization_request.name} » (numéro #{authorization_request.formatted_id}) requiert des modifications", 'consulter votre demande')
    end

    it_behaves_like 'a mail whose html part mirrors its text part'
  end

  describe 'HubEE validation templates' do
    let(:hubee_account_instructions) do
      [
        'Un compte de type administrateur a été créé pour vous',
        'e-mail d’initialisation de mot de passe',
        'Guide d’activation des abonnements'
      ]
    end

    %i[hubee_cert_dc hubee_dila].product(%i[approve reopening_approve]).each do |kind, event|
      context "with #{kind} on #{event}" do
        subject(:text) { decoded_text_body(described_class.with(authorization_request:).public_send(event)) }

        let(:authorization_request) { create(:authorization_request, kind, :validated) }

        it 'names the local administrator designated by the applicant' do
          expect(text).to include('vous avez désigné Dupont Administrateur metier Jean Administrateur metier en tant qu’administrateur local HubEE')
        end

        it 'tells the local administrator was notified, without promising them instructions' do
          expect(text).to include('Un e-mail lui a été envoyé pour l’en informer.')
          expect(text).to include('Nous vous recommandons de vous assurer qu’il procède rapidement à l’activation de l’abonnement.')
          expect(text).not_to include('instructions détaillées')
        end

        it 'signs off on behalf of the team of the authorization definition' do
          expect(text).to include("L'équipe #{authorization_request.definition.name}")
        end

        it 'does not give HubEE account instructions' do
          expect(text).not_to include(*hubee_account_instructions)
        end

        context 'when the applicant designated themselves as local administrator' do
          before { authorization_request.administrateur_metier_email = authorization_request.applicant.email }

          it 'does not give HubEE account instructions' do
            expect(text).not_to include(*hubee_account_instructions)
          end

          it 'does not mention any designated local administrator' do
            expect(text).not_to include('vous avez désigné')
          end
        end
      end
    end
  end

  describe '#reopening_approve' do
    subject(:mail) do
      described_class.with(
        authorization_request:
      ).reopening_approve
    end

    let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated) }

    it 'sends the email to the applicant' do
      expect(mail.to).to eq([authorization_request.applicant.email])
    end

    it 'renders valid template' do
      text = decoded_text_body(mail)
      expect(text).to match('a été validée')
      expect(text).to match('demande de mise à jour')
    end

    it 'names the new authorization in the subject and links the text and html parts to it' do
      authorization = authorization_request.latest_authorization

      expect(mail.subject).to eq("Votre demande de mise à jour #{authorization_request.formatted_id} a été validée : habilitation #{authorization.formatted_id} délivrée")
      expect([decoded_text_body(mail), decoded_html_body(mail)]).to all(include("elle a donné lieu à l’habilitation #{authorization.formatted_id}", "/habilitations/#{authorization.id}"))
    end

    %i[france_connect pro_connect_service_provider pro_connect_identity_provider api_ingres api_r2p_sandbox].each do |kind|
      describe "#{kind} custom template" do
        let(:authorization_request) { create(:authorization_request, kind, :validated) }

        it 'names the new authorization and links to it' do
          authorization = authorization_request.latest_authorization

          expect(decoded_text_body(mail)).to include('Votre demande de mise à jour', "a été validée : elle a donné lieu à l’habilitation #{authorization.formatted_id}", "/habilitations/#{authorization.id}")
        end
      end
    end

    describe 'FranceConnect' do
      let(:authorization_request) { create(:authorization_request, :france_connect, :validated) }

      it 'renders valid custom template for reopening' do
        text = decoded_text_body(mail)
        expect(text).to match("Votre demande de mise à jour a été validée : elle a donné lieu à l’habilitation #{authorization_request.latest_authorization.formatted_id}")
        expect(text).to match('demande-modification-fs-fc')
        expect(text).to match('demarches-simplifiees.fr')
      end
    end

    it_behaves_like 'a mail whose html part mirrors its text part'
  end

  describe '#reopening_refuse' do
    subject(:mail) do
      described_class.with(
        authorization_request:
      ).reopening_refuse
    end

    let(:authorization_request) { create(:authorization_request, :api_entreprise, :refused) }

    it 'sends the email to the applicant' do
      expect(mail.to).to eq([authorization_request.applicant.email])
    end

    it 'renders valid template, with denial reason' do
      text = decoded_text_body(mail)
      expect(text).to match('a été refusée')
      expect(text).to match('demande de mise à jour')
      expect(text).to match(authorization_request.denial.reason)
    end

    it_behaves_like 'a mail whose html part mirrors its text part'
  end

  describe '#submit' do
    subject(:mail) { described_class.with(authorization_request:).submit }

    context 'when messaging is enabled' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :submitted, last_submitted_at: 1.day.ago) }

      it 'sends the email to the applicant' do
        expect(mail.to).to eq([authorization_request.applicant.email])
      end

      it 'renders valid template with legal content' do
        text = decoded_text_body(mail)
        expect(text).to match('accusons réception')
        expect(text).to match(authorization_request.id.to_s)
        expect(text).to match('CRPA')
      end

      it 'includes the messages url' do
        expect(decoded_text_body(mail)).to match('messagerie')
      end
    end

    context 'when messaging is disabled' do
      let(:authorization_request) { create(:authorization_request, :api_sfip_sandbox, :submitted, last_submitted_at: 1.day.ago) }

      it 'includes the support email' do
        expect(decoded_text_body(mail)).to match(authorization_request.definition.support_email)
      end

      it 'does not include the messages url' do
        expect(decoded_text_body(mail)).not_to match('messagerie')
      end

      it_behaves_like 'a mail whose html part mirrors its text part'
    end
  end

  describe '#reopening_submit' do
    subject(:mail) { described_class.with(authorization_request:).reopening_submit }

    context 'when messaging is enabled' do
      let(:authorization_request) { create(:authorization_request, :api_entreprise, :reopened_and_submitted) }

      it 'sends the email to the applicant' do
        expect(mail.to).to eq([authorization_request.applicant.email])
      end

      it 'renders valid template with legal content' do
        text = decoded_text_body(mail)
        expect(text).to match('accusons réception')
        expect(text).to match(authorization_request.id.to_s)
        expect(text).to match('CRPA')
      end

      it 'includes the messages url' do
        expect(decoded_text_body(mail)).to match('messagerie')
      end
    end

    context 'when messaging is disabled' do
      let(:authorization_request) { create(:authorization_request, :api_sfip_sandbox, :reopened_and_submitted) }

      it 'includes the support email' do
        expect(decoded_text_body(mail)).to match(authorization_request.definition.support_email)
      end

      it 'does not include the messages url' do
        expect(decoded_text_body(mail)).not_to match('messagerie')
      end

      it_behaves_like 'a mail whose html part mirrors its text part'
    end
  end

  describe '#reopening_request_changes' do
    subject(:mail) do
      described_class.with(
        authorization_request:
      ).reopening_request_changes
    end

    let(:authorization_request) { create(:authorization_request, :api_entreprise, :changes_requested) }

    it 'sends the email to the applicant' do
      expect(mail.to).to eq([authorization_request.applicant.email])
    end

    it 'renders valid template, with modification request reason' do
      text = decoded_text_body(mail)
      expect(text).to match('demande de mise à jour')
      expect(text).to match('des modifications')
      expect(text).to match(authorization_request.modification_request.reason)
    end

    it_behaves_like 'a mail whose html part mirrors its text part'
  end

  describe 'HubEE file retention notice' do
    let(:notice) { 'vous disposerez de 7 jours à compter de cette date pour télécharger le fichier' }
    let(:deletion) { 'Une fois ce délai passé, le fichier sera automatiquement supprimé de HubEE.' }
    let(:habilitation_type) do
      create(:habilitation_type,
        contact_types: ['contact_metier'],
        blocks: [{ 'name' => 'basic_infos' }, { 'name' => 'cnous_data_extraction_criteria' }, { 'name' => 'contacts' }])
    end

    def cnous_authorization_request(*traits)
      create(:authorization_request, *traits, type: habilitation_type.authorization_request_type, form_uid: habilitation_type.slug)
    end

    before do
      AuthorizationDefinition.reset!
      AuthorizationRequestForm.reset!
    end

    after do
      AuthorizationDefinition.reset!
      AuthorizationRequestForm.reset!
    end

    describe '#approve' do
      subject(:mail) { described_class.with(authorization_request:).approve }

      let(:authorization_request) { cnous_authorization_request(:validated) }

      it 'warns the applicant in the text part that the file is deleted from HubEE after 7 days' do
        text = decoded_text_body(mail)

        expect(text).to include("⚠️ Attention : selon la date indiquée dans votre demande pour la réception du fichier, #{notice}.")
        expect(text).to include(deletion)
      end

      it 'warns the applicant in the HTML part, the emoji being hidden from screen readers' do
        html = decoded_html_body(mail)

        expect(html).to include('<span aria-hidden="true">⚠️</span> Attention :')
        expect(html).to include('7 jours à compter de cette date pour télécharger le fichier')
        expect(html).to include(deletion)
      end

      it 'keeps the instructor message after the notice' do
        authorization_request.latest_authorization.update!(message: 'Message de l’instructeur')

        text = decoded_text_body(mail)

        expect(text.index(deletion)).to be < text.index('Message de l’instructeur')
      end
    end

    describe '#reopening_approve' do
      subject(:mail) { described_class.with(authorization_request:).reopening_approve }

      let(:authorization_request) { cnous_authorization_request(:validated) }

      it 'warns the applicant in both parts' do
        expect(decoded_text_body(mail)).to include(notice)
        expect(decoded_html_body(mail)).to include(deletion)
      end
    end

    describe '#refuse' do
      subject(:mail) { described_class.with(authorization_request:).refuse }

      let(:authorization_request) { cnous_authorization_request(:refused) }

      it 'does not include the notice' do
        expect(decoded_text_body(mail)).not_to include(deletion)
      end
    end

    describe 'another kind of authorization request' do
      subject(:mail) { described_class.with(authorization_request:).approve }

      let(:authorization_request) { create(:authorization_request, :api_entreprise, :validated) }

      it 'does not include the notice' do
        expect(decoded_text_body(mail)).not_to include(deletion)
        expect(decoded_html_body(mail)).not_to include(deletion)
      end
    end
  end
end
