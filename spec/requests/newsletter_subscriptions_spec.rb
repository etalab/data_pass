RSpec.describe 'Lettre d’information de DataPass' do
  let(:brevo_url) { 'https://api.brevo.com/v3/contacts/doubleOptinConfirmation' }

  before { Rails.cache.clear }

  def subscribe(email: 'jean.dupont@example.com', website: nil)
    post newsletter_subscriptions_path, params: { newsletter_subscription: { email: }, website: }
  end

  describe 'POST /lettre-information' do
    context 'when Brevo accepts the request' do
      before { stub_request(:post, brevo_url).to_return(status: 201) }

      it 'asks Brevo for a double opt-in on the test list and confirms the request' do
        subscribe

        expect(WebMock).to have_requested(:post, brevo_url).with(
          body: {
            'email' => 'jean.dupont@example.com',
            'includeListIds' => [4],
            'templateId' => 1,
            'redirectionUrl' => 'http://localhost:3000/lettre-information/confirmation',
          },
        )
        expect(response).to have_http_status(:ok)
        expect(response.body).to include('Demande d’inscription enregistrée')
      end

      it 'uses the production list, template and host in production' do
        allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new('production'))

        subscribe

        expect(WebMock).to have_requested(:post, brevo_url).with(
          body: hash_including(
            'includeListIds' => [3],
            'templateId' => 2,
            'redirectionUrl' => 'https://datapass.api.gouv.fr/lettre-information/confirmation',
          ),
        )
      end
    end

    context 'when the address is malformed' do
      it 'shows the error under the field without calling Brevo' do
        subscribe(email: 'pas-une-adresse')

        expect(WebMock).not_to have_requested(:post, brevo_url)
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('L’adresse électronique n’est pas valide.')
      end
    end

    context 'when Brevo rejects the address' do
      before do
        stub_request(:post, brevo_url).to_return(
          status: 400,
          headers: { 'Content-Type' => 'application/json' },
          body: { code: 'invalid_parameter', message: 'email is not valid' }.to_json,
        )
        allow(Sentry).to receive(:capture_exception)
        allow(Rails.logger).to receive(:warn)
      end

      it 'shows the error under the field without alerting Sentry, and logs the Brevo error code' do
        subscribe(email: 'test@test')

        expect(WebMock).to have_requested(:post, brevo_url)
        expect(response.body).to include('L’adresse électronique n’est pas valide.')
        expect(Sentry).not_to have_received(:capture_exception)
        expect(Rails.logger).to have_received(:warn).with(a_string_including('invalid_parameter'))
      end
    end

    shared_examples 'an unavailable Brevo' do
      before { allow(Sentry).to receive(:capture_exception) }

      it 'asks to retry later and alerts Sentry without the address' do
        subscribe

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('L’inscription n’a pas pu aboutir, merci de réessayer plus tard.')
        expect(Sentry).to have_received(:capture_exception).with(
          satisfy { |error| error.is_a?(BrevoAPIClient::Error) && error.cause.nil? },
        )
      end
    end

    context 'when Brevo refuses the API key' do
      before { stub_request(:post, brevo_url).to_return(status: 401) }

      it_behaves_like 'an unavailable Brevo'
    end

    context 'when Brevo refuses our settings' do
      before do
        stub_request(:post, brevo_url).to_return(
          status: 400,
          headers: { 'Content-Type' => 'application/json' },
          body: { code: 'invalid_parameter', message: 'templateId is not valid' }.to_json,
        )
      end

      it_behaves_like 'an unavailable Brevo'
    end

    context 'when Brevo answers 400 without an error body' do
      before { stub_request(:post, brevo_url).to_return(status: 400) }

      it_behaves_like 'an unavailable Brevo'
    end

    context 'when Brevo fails' do
      before { stub_request(:post, brevo_url).to_return(status: 500) }

      it_behaves_like 'an unavailable Brevo'
    end

    context 'when Brevo does not answer in time' do
      before { stub_request(:post, brevo_url).to_timeout }

      it_behaves_like 'an unavailable Brevo'
    end

    context 'when the honeypot is filled' do
      it 'answers like a success without calling Brevo' do
        subscribe(website: 'http://spam.example')

        expect(WebMock).not_to have_requested(:post, brevo_url)
        expect(response.body).to include('Demande d’inscription enregistrée')
      end
    end

    context 'when 11 requests come from the same IP within a minute' do
      before { stub_request(:post, brevo_url).to_return(status: 201) }

      it 'sends the first 10 to Brevo and refuses the 11th' do
        11.times { |index| subscribe(email: "inscrit#{index}@example.com") }

        expect(WebMock).to have_requested(:post, brevo_url).times(10)
        expect(response).to have_http_status(:too_many_requests)
        expect(response.body).to include('Trop de demandes d’inscription, merci de réessayer dans une minute.')
      end
    end
  end

  describe 'GET /lettre-information/confirmation' do
    before do
      stub_request(:post, brevo_url).to_return(status: 201)
      10.times { |index| subscribe(email: "inscrit#{index}@example.com") }
    end

    it 'confirms the subscription, even after 10 requests from the same IP' do
      get newsletter_subscription_confirmation_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Inscription confirmée')
    end

    it 'does not answer another format than HTML' do
      get '/lettre-information/confirmation.json'

      expect(response).to have_http_status(:not_found)
    end

    it 'answers in HTML when the client asks for JSON' do
      get newsletter_subscription_confirmation_path, headers: { 'Accept' => 'application/json' }

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq('text/html')
    end
  end
end
