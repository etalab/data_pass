RSpec.describe ApplicationMailer do
  describe 'links host' do
    subject(:mail) { WebhookMailer.with(webhook:).fail }

    let(:webhook) { create(:webhook, authorization_definition_id: 'api_entreprise') }

    before { create(:user, :developer, authorization_request_types: %w[api_entreprise]) }

    {
      'production' => 'https://datapass.api.gouv.fr',
      'staging' => 'https://staging.datapass.api.gouv.fr',
      'sandbox' => 'https://sandbox.datapass.api.gouv.fr'
    }.each do |environment, expected_host|
      context "when in #{environment}" do
        before do
          Rails.application.reload_routes_unless_loaded
          allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new(environment))
        end

        it 'builds links on the canonical domain, without provider subdomain' do
          expect(decoded_text_body(mail)).to include("#{expected_host}/developpeurs/webhooks/#{webhook.id}/tentatives")
        end
      end
    end
  end

  describe 'email addresses in the html part' do
    subject(:html) { decoded_html_body(mailer_class.with(address:, subject: 'Contact').contact) }

    let(:mailer_class) do
      Class.new(described_class) do
        def self.name = 'ContactMailer'

        def contact
          mail(to: 'demandeur@exemple.fr', subject: params[:subject]) do |format|
            format.text { render plain: "Écrivez à #{params[:address]}, merci." }
          end
        end
      end
    end

    {
      "jean.o'connor@mairie.fr" => ['mailto:jean.o%27connor@mairie.fr', 'jean.o&#39;connor@mairie.fr'],
      'r&d@exemple.gouv.fr' => ['mailto:r%26d@exemple.gouv.fr', 'r&amp;d@exemple.gouv.fr'],
      'registre@exemple.gouv.fr' => ['mailto:registre@exemple.gouv.fr', 'registre@exemple.gouv.fr']
    }.each do |address, (href, escaped_address)|
      context "when the address is #{address}" do
        let(:address) { address }

        it 'links to the whole address, as written' do
          expect(html).to include(%(Écrivez à <a href="#{href}">#{escaped_address}</a>, merci.))
        end
      end
    end

    %w[https://user:pass@exemple.fr/doc https://exemple.fr/a,jean@mairie.fr].each do |url|
      context "when an url holds something like an address, as in #{url}" do
        let(:address) { url }

        it 'leaves the url whole, for the url links of the interceptor' do
          expect(html).to include("Écrivez à #{url}, merci.")
          expect(html).not_to include('mailto:')
        end
      end
    end

    context 'when the text holds html' do
      let(:address) { '<b>registre@exemple.gouv.fr</b>' }

      it 'escapes the text around the link' do
        expect(html).to include('&lt;b&gt;<a href="mailto:registre@exemple.gouv.fr">registre@exemple.gouv.fr</a>&lt;/b&gt;')
      end
    end
  end
end
