RSpec.describe 'Wallet registry summary layout' do
  let(:organization) { create(:organization, siret: '21920023500014') }
  let(:user) { create(:user).tap { |applicant| applicant.add_to_organization(organization, current: true) } }
  let(:summary_path) { summary_authorization_request_form_path(form_uid: 'registre-wallet', id: authorization_request.id) }
  let(:page) { response.parsed_body }

  before do
    sign_in(user)
    get summary_path
  end

  context 'with a draft' do
    let(:authorization_request) { create(:authorization_request, :registre_wallet, :draft, applicant: user, organization:, fill_all_attributes: true) }

    it 'leaves out the generic organization and applicant block' do
      expect(page.css('.organization-and-applicant')).to be_empty
    end

    it 'shows no wizard step' do
      expect(page.css('.wx-step-head')).to be_empty
    end
  end

  context 'with a submitted request' do
    let(:authorization_request) { create(:authorization_request, :registre_wallet, :submitted, applicant: user, organization:, fill_all_attributes: true) }

    it 'reads without the draft header, the save time nor a wizard step' do
      expect(page.css('.wx-head, .wx-step-head')).to be_empty
      expect(response.body).not_to include('Brouillon enregistré')
    end

    it 'leaves out the generic organization and applicant block' do
      expect(page.css('.organization-and-applicant')).to be_empty
    end
  end
end
