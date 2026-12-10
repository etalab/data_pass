require 'rails_helper'

RSpec.describe SpecificOrDefaultHelper do
  describe '#specific_or_default_path' do
    subject(:path) { helper.specific_or_default_path(specific_paths:, default_path: 'authorization_request_forms/blocks/default/legal') }

    context 'when the first specific path exists' do
      let(:specific_paths) { %w[authorization_request_forms/blocks/api_particulier/legal authorization_request_forms/blocks/dgfip/legal] }

      it { is_expected.to eq('authorization_request_forms/blocks/api_particulier/legal') }
    end

    context 'when only a later specific path exists' do
      let(:specific_paths) { %w[authorization_request_forms/blocks/unknown/legal authorization_request_forms/blocks/api_particulier/legal] }

      it { is_expected.to eq('authorization_request_forms/blocks/api_particulier/legal') }
    end

    context 'when no specific path exists' do
      let(:specific_paths) { %w[authorization_request_forms/blocks/unknown/legal] }

      it { is_expected.to eq('authorization_request_forms/blocks/default/legal') }
    end

    context 'with templates rather than partials' do
      it 'looks for a template' do
        expect(helper.specific_or_default_path(specific_paths: %w[authorization_request_forms/introductions/registre_wallet], default_path: 'authorization_request_forms/introductions/show', partial: false)).to eq('authorization_request_forms/introductions/registre_wallet')
      end

      it 'does not take a partial for a template' do
        expect(helper.specific_or_default_path(specific_paths: %w[authorization_request_forms/blocks/api_particulier/legal], default_path: 'authorization_request_forms/introductions/show', partial: false)).to eq('authorization_request_forms/introductions/show')
      end
    end
  end

  describe 'paths by use' do
    let(:authorization_request) { build(:authorization_request, :api_particulier) }
    let(:registre_wallet) { instance_double(AuthorizationDefinition, id: 'registre_wallet') }
    let(:api_particulier) { instance_double(AuthorizationDefinition, id: 'api_particulier') }

    it 'gives the form block of the definition, or the default one' do
      expect([helper.form_block_partial(authorization_request, 'legal'), helper.form_block_partial(authorization_request, 'contacts')]).to eq(%w[authorization_request_forms/blocks/api_particulier/legal authorization_request_forms/blocks/default/contacts])
    end

    it 'gives the editable block of the definition, or the default one' do
      expect([helper.editable_block_partial(authorization_request, 'legal'), helper.editable_block_partial(authorization_request, 'contacts')]).to eq(%w[authorization_request_forms/blocks/api_particulier/legal authorization_request_forms/blocks/default/contacts])
    end

    it 'gives the summary block of the definition, or the default one' do
      expect([helper.summary_block_partial(authorization_request, 'scopes'), helper.summary_block_partial(authorization_request, 'contacts')]).to eq(%w[authorization_requests/blocks/api_particulier/scopes authorization_requests/blocks/default/contacts])
    end

    it 'gives the unauthenticated start of the definition, or the default one' do
      expect([helper.unauthenticated_start_partial(registre_wallet), helper.unauthenticated_start_partial(api_particulier)]).to eq(%w[authorization_requests/unauthenticated_start/registre_wallet/start authorization_requests/unauthenticated_start/default_start])
    end

    it 'gives the form header of the definition, or the default one' do
      wallet_request = build(:authorization_request, :registre_wallet)

      expect([helper.form_header_partial(wallet_request), helper.form_header_partial(authorization_request)]).to eq(%w[authorization_request_forms/registre_wallet/header authorization_request_forms/build/header])
    end

    it 'gives the form body of the definition, or the default one' do
      wallet_request = build(:authorization_request, :registre_wallet)

      expect([helper.form_body_partial(wallet_request), helper.form_body_partial(authorization_request)]).to eq(%w[authorization_request_forms/registre_wallet/body authorization_request_forms/body])
    end

    it 'gives the introduction of the definition, or the default one' do
      expect([helper.introduction_template(registre_wallet), helper.introduction_template(api_particulier)]).to eq(%w[authorization_request_forms/introductions/registre_wallet authorization_request_forms/introductions/show])
    end
  end
end
