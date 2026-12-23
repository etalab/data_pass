require 'rails_helper'

RSpec.describe HubEEMailer do
  describe '#administrateur_metier' do
    { cert_dc: :hubee_cert_dc, dila: :hubee_dila }.each do |kind, trait|
      context "with #{kind}" do
        let(:mail) { described_class.with(authorization_request:).administrateur_metier(kind) }

        let(:authorization_request) { create(:authorization_request, trait, :validated) }

        it 'renders the headers' do
          expect(mail.to).to eq([authorization_request.administrateur_metier_email])
        end

        it 'tells who designated them as local administrator' do
          expect(decoded_text_body(mail)).to include("en tant qu’administrateur local HubEE par : #{authorization_request.applicant.full_name}")
        end

        it 'tells newcomers that HubEE sends them an invitation' do
          expect(decoded_text_body(mail)).to include('Vous n’aviez pas encore de compte utilisateur sur le portail ? Vous recevrez une invitation de la part de l’équipe HubEE prochainement par mail (pensez à vérifier vos spams).')
        end

        it 'tells existing users to sign in with ProConnect' do
          expect(decoded_text_body(mail)).to include('Vous aviez déjà un compte utilisateur sur le portail HubEE ? Connectez-vous au portail via ProConnect.')
        end

        it 'does not give HubEE account instructions' do
          expect(decoded_text_body(mail)).not_to include(
            'un compte utilisateur a été créé pour vous',
            'e-mail d’initialisation de mot de passe',
            'Guide d’activation des abonnements'
          )
        end

        it_behaves_like 'a mail whose html part mirrors its text part'
      end
    end
  end

  describe '#formulaire_qf_validation' do
    subject(:mail) { described_class.with(authorization_request:).formulaire_qf_validation }

    let(:recipients) { %w[support-hubee@yopmail.com] }
    let(:authorization_request) { create(:authorization_request, :formulaire_qf, :validated) }

    before do
      allow(Setting).to receive(:fetch).and_call_original
      allow(Setting).to receive(:fetch).with(:hubee_formulaire_qf_notification_emails).and_return(recipients)
    end

    it 'is sent to the HubEE support recipients from credentials' do
      expect(mail.to).to eq(recipients)
    end

    it 'renders a subject naming the delivered authorization and the organization' do
      expect(mail.subject).to eq("[DataPass] Habilitation FQF #{authorization_request.latest_authorization.formatted_id} délivrée — #{authorization_request.organization.name}")
    end

    it 'links the validated request to the authorization it gave rise to' do
      expect(decoded_text_body(mail)).to include("la demande #{authorization_request.formatted_id}", "a donné lieu à l’habilitation #{authorization_request.latest_authorization.formatted_id}")
    end

    it 'renders the request name, form name and organization siret' do
      expect(decoded_text_body(mail)).to include(authorization_request.name, authorization_request.form.name, authorization_request.organization.siret)
    end

    context 'when the request comes from a formulaire QF without editor' do
      it 'does not mention any editor' do
        expect(decoded_text_body(mail)).not_to include('Éditeur')
      end
    end

    context 'when the request comes from an editor form' do
      let(:authorization_request) { create(:authorization_request, :api_particulier_3d_ouest, :validated, modalities: %w[params formulaire_qf]) }

      it 'renders the editor name' do
        expect(decoded_text_body(mail)).to include('Éditeur : 3D Ouest')
      end
    end

    context 'when no recipient is configured' do
      let(:recipients) { [] }

      before { allow(Sentry).to receive(:capture_message) }

      it 'does not send any email' do
        expect(mail.message).to be_a(ActionMailer::Base::NullMail)
      end

      it 'does not report anything outside production' do
        mail.message

        expect(Sentry).not_to have_received(:capture_message)
      end

      context 'when the application runs in production' do
        before { allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new('production')) }

        it 'reports the missing configuration to Sentry' do
          mail.message

          expect(Sentry).to have_received(:capture_message).with(/no recipient configured/, level: :warning)
        end
      end
    end

    it_behaves_like 'a mail whose html part mirrors its text part'
  end
end
