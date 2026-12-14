RSpec.describe 'Authorization requests access' do
  let(:user) { create(:user) }

  before do
    sign_in(user)
  end

  describe 'new' do
    subject(:new_authorization_request) do
      get authorization_request_form_introduction_path(form_uid: authorization_request_form.uid)

      response
    end

    context 'with a basic form' do
      let(:authorization_request_form) { AuthorizationRequestForm.find('hubee-cert-dc') }

      context 'when there is no authorization request' do
        it { is_expected.to have_http_status(:ok) }
      end

      context 'when there is one authorization request' do
        before do
          create(:authorization_request, :portail_hubee_demarche_certdc, organization: user.current_organization)
        end

        it { is_expected.to have_http_status(:ok) }
      end
    end
  end

  describe 'create' do
    subject(:new_authorization_request) do
      post authorization_request_forms_path(form_uid: authorization_request_form.uid)

      response
    end

    context 'with a basic form' do
      let(:authorization_request_form) { AuthorizationRequestForm.find('hubee-cert-dc') }

      context 'when there is no authorization request' do
        it { is_expected.to have_http_status(:found) }
      end

      context 'when there is one authorization request' do
        before do
          create(:authorization_request, :portail_hubee_demarche_certdc, organization: user.current_organization)
        end

        it 'sends the applicant back to the definition page, which explains how to go on' do
          expect(new_authorization_request).to redirect_to(new_authorization_request_path(definition_id: 'hubee_cert_dc'))
          expect(flash[:error]).to include(title: I18n.t('application.user_not_authorized.title'))
        end
      end
    end

    ended_states = %i[refused revoked]
    active_states = %i[draft submitted changes_requested validated]

    {
      'hubee-cert-dc' => [:portail_hubee_demarche_certdc, 'hubee_cert_dc'],
      'hubee-impayes-loyer' => [:hubee_impayes_loyer, 'hubee_impayes_loyer']
    }.each do |form_uid, (factory_trait, definition_id)|
      context "with the #{form_uid} form" do
        let(:authorization_request_form) { AuthorizationRequestForm.find(form_uid) }
        let(:request_class) { authorization_request_form.authorization_request_class }

        active_states.each do |active_state|
          context "when the previous authorization request is #{active_state}" do
            before do
              create(:authorization_request, factory_trait, active_state, organization: user.current_organization)
            end

            it 'sends the applicant back to the definition page without creating a new request' do
              expect { new_authorization_request }.not_to(change { request_class.where(organization: user.current_organization).count })
              expect(new_authorization_request).to redirect_to(new_authorization_request_path(definition_id:))
            end
          end
        end

        ended_states.each do |ended_state|
          context "when the only authorization request is #{ended_state}" do
            before do
              create(:authorization_request, factory_trait, ended_state, organization: user.current_organization)
            end

            it { is_expected.to have_http_status(:found) }

            it 'creates a new authorization request instead of failing on the database unicity index' do
              expect { new_authorization_request }.to change { request_class.where(organization: user.current_organization).count }.by(1)
            end
          end
        end
      end
    end
  end

  describe 'show' do
    subject(:show_authorization_request) do
      get authorization_request_form_path(form_uid: authorization_request.form_uid, id: authorization_request.id)

      response
    end

    context 'when user is applicant and has the correct current organization' do
      describe 'in draft state' do
        let(:authorization_request) { create(:authorization_request, :portail_hubee_demarche_certdc, :draft, organization: user.current_organization, applicant: user) }

        it { is_expected.to have_http_status(:ok) }
      end

      describe 'in submitted state' do
        let(:authorization_request) { create(:authorization_request, :portail_hubee_demarche_certdc, :submitted, organization: user.current_organization, applicant: user) }

        it 'redirects to summary' do
          expect(show_authorization_request).to redirect_to(summary_authorization_request_form_path(form_uid: authorization_request.form_uid, id: authorization_request.id))
        end
      end
    end

    context 'when user is applicant but has not the correct current organization' do
      let(:another_organization) do
        organization = create(:organization)
        user.organizations << organization
        organization
      end

      let(:authorization_request) { create(:authorization_request, :portail_hubee_demarche_certdc, applicant: user, organization: another_organization) }

      it_behaves_like 'an unauthorized access'
    end
  end

  describe 'summary' do
    subject(:summary_authorization_request) do
      get summary_authorization_request_form_path(form_uid: authorization_request.form_uid, id: authorization_request.id)

      response
    end

    context 'when user is applicant and has the correct current organization' do
      let(:authorization_request) { create(:authorization_request, :portail_hubee_demarche_certdc, organization: user.current_organization, applicant: user) }

      context 'when authorization request is in draft and not fully filled' do
        let(:authorization_request) { create(:authorization_request, :api_entreprise, :draft, organization: user.current_organization, applicant: user) }

        it 'redirects to the form' do
          expect(summary_authorization_request).to redirect_to(authorization_request_form_path(id: authorization_request.id, form_uid: authorization_request.form_uid))
        end
      end
    end

    context 'when user is within the organization but not the applicant' do
      let(:authorization_request) { create(:authorization_request, :portail_hubee_demarche_certdc, organization: user.current_organization) }

      it { is_expected.to have_http_status(:ok) }

      it 'renders the summary' do
        expect(summary_authorization_request).to render_template('authorization_request_forms/summary')
      end
    end

    context 'when user is applicant but has not the correct current organization' do
      let(:another_organization) do
        organization = create(:organization)
        user.organizations << organization
        organization
      end

      let(:authorization_request) { create(:authorization_request, :portail_hubee_demarche_certdc, applicant: user, organization: another_organization) }

      it_behaves_like 'an unauthorized access'
    end
  end
end
