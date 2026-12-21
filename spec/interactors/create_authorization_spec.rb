RSpec.describe CreateAuthorization, type: :interactor do
  describe '#call' do
    subject(:create_authorization) { described_class.call(authorization_request:, authorization_message:) }

    let!(:authorization_request) { create(:authorization_request, form_uid, fill_all_attributes: true) }
    let(:authorization_message) { nil }

    context 'when authorization is created' do
      let(:form_uid) { :api_particulier }

      it 'creates an authorization for api_particulier' do
        expect { subject }.to change(Authorization, :count).by(1)
      end

      it 'stores the form_uid from the authorization request' do
        subject
        expect(create_authorization.authorization.form_uid).to eq(authorization_request.form_uid)
      end
    end

    context 'with a submitted wallet registry request' do
      let(:form_uid) { :registre_wallet }

      before { authorization_request.update!(wallet_organization_identifier: 'FR-SIREN.sandbox.219200235') }

      it 'keeps the identifier of the organization in the registry' do
        expect(create_authorization.authorization.data['wallet_organization_identifier']).to eq('FR-SIREN.sandbox.219200235')
      end
    end

    context 'when authorization message is provided' do
      let(:form_uid) { :api_particulier }
      let(:authorization_message) { 'Custom approval message' }

      it 'stores the message in the authorization' do
        subject
        expect(create_authorization.authorization.message).to eq('Custom approval message')
      end
    end

    context 'when authorization message is blank' do
      let(:form_uid) { :api_particulier }
      let(:authorization_message) { '' }

      it 'creates authorization with blank message' do
        subject
        expect(create_authorization.authorization.message).to be_blank
      end
    end

    context 'when documents are attached' do
      let(:form_uid) { :api_particulier }
      let(:file) { fixture_file_upload('spec/fixtures/another_dummy.pdf', 'application/pdf') }

      before do
        File.open('spec/fixtures/another_dummy.pdf') do |file|
          authorization_request.cadre_juridique_document.attach(io: file, filename: 'another_document.pdf')
        end
      end

      it 'attaches the file to the document' do
        create_authorization
        expect(create_authorization.authorization.documents.first.files.count).to eq(1)
      end
    end

    context 'with multiple files' do
      let(:form_uid) { :api_particulier }
      let(:files) do
        [
          fixture_file_upload('spec/fixtures/dummy.pdf', 'application/pdf'),
          fixture_file_upload('spec/fixtures/another_dummy.pdf', 'application/pdf')
        ]
      end

      before do
        authorization_request.update(cadre_juridique_document: files)
      end

      it 'attaches all files to the document' do
        subject
        expect(create_authorization.authorization.documents.first.files.count).to eq(2)
      end
    end
  end
end
