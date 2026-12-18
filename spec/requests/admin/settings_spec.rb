RSpec.describe 'Admin::Settings' do
  let(:admin) { create(:user, :admin) }
  let(:secret) { 'current-secret-of-the-insee-account' }

  before do
    Setting.invalidate_cache!
    Setting.set(:insee_password, secret)
    sign_in(admin)
  end

  describe 'GET /admin/reglages' do
    subject(:get_index) do
      get admin_settings_path
      response
    end

    it { is_expected.to have_http_status(:ok) }

    it 'still lists the settings when one of them holds a value its type cannot read' do
      Setting.set(:insee_refresh_batch_size, 'beaucoup')

      get_index

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Valeur illisible pour ce type de réglage')
    end

    it 'lists every setting under its group and flags the overridden ones' do
      get_index

      expect(response.body).to include('Appels à l’INSEE', 'Mot de passe INSEE', 'Appels INSEE par minute', 'Surchargé')
    end

    it 'shows only the beginning of a secret' do
      get_index

      expect(response.body).to include('curr…')
      expect(response.body).not_to include(secret)
    end

    it 'offers no change of a setting kept to the console' do
      get_index

      expect(response.body).to include('Modifiable en console uniquement')
      expect(response.body).not_to include(edit_admin_setting_path('proconnect_id_token_signature_check'))
    end

    context 'when user is not admin' do
      before { sign_in(create(:user)) }

      it_behaves_like 'an unauthorized access'
    end
  end

  describe 'GET /admin/reglages/:key/edit' do
    subject(:get_edit) do
      get edit_admin_setting_path(key)
      response
    end

    let(:key) { 'insee_calls_per_minute' }

    it { is_expected.to have_http_status(:ok) }

    it 'fills the field with the current value' do
      get_edit

      expect(response.body).to include('value="250"')
    end

    context 'with a secret' do
      let(:key) { 'insee_password' }

      it 'leaves the secret out of the page' do
        get_edit

        expect(response.body).not_to include(secret)
      end
    end

    context 'with a key that is not declared' do
      let(:key) { 'not_declared' }

      it { is_expected.to have_http_status(:not_found) }
    end

    context 'with a setting kept to the console' do
      let(:key) { 'proconnect_id_token_signature_check' }

      it { is_expected.to redirect_to(admin_settings_path) }
    end

    context 'when user is not admin' do
      before { sign_in(create(:user)) }

      it_behaves_like 'an unauthorized access'
    end
  end

  describe 'PATCH /admin/reglages/:key' do
    subject(:patch_update) do
      patch admin_setting_path(key), params: { setting: { value:, reason: } }
      response
    end

    let(:key) { 'insee_calls_per_minute' }
    let(:value) { '100' }
    let(:reason) { 'Quota abaissé par l’INSEE' }

    it { is_expected.to redirect_to(admin_settings_path) }
    it { is_expected.to have_http_status(:see_other) }

    it 'changes the setting and records the admin and the reason' do
      expect { patch_update }.to change { Setting.fetch(:insee_calls_per_minute) }.to(100)

      expect(AdminEvent.last).to have_attributes(name: 'setting_updated', admin:, reason: 'Quota abaissé par l’INSEE')
    end

    context 'without a reason' do
      let(:reason) { '' }

      it { is_expected.to have_http_status(:unprocessable_content) }

      it 'changes nothing and says what is missing' do
        expect { patch_update }.not_to(change { Setting.fetch(:insee_calls_per_minute) })

        expect(response.body).to include('Raison du changement doit être renseignée')
      end
    end

    context 'with a value the type cannot read' do
      let(:value) { 'beaucoup' }

      it { is_expected.to have_http_status(:unprocessable_content) }

      it 'says what is expected' do
        patch_update

        expect(response.body).to include('doit être un nombre entier supérieur à zéro')
      end
    end

    context 'with a secret' do
      let(:key) { 'insee_password' }
      let(:value) { 'brand-new-secret-of-the-insee-account' }

      it 'replaces the secret' do
        expect { patch_update }.to change { Setting.fetch(:insee_password) }.to(value)
      end

      it 'keeps the secret out of the logs' do
        logs = StringIO.new
        Rails.logger.broadcast_to(ActiveSupport::Logger.new(logs))

        patch_update

        expect(logs.string).to include('Parameters:', '[FILTERED]')
        expect(logs.string).not_to include(value)
      end

      context 'without a reason' do
        let(:reason) { '' }

        it 'gives the page back without any secret in it' do
          patch_update

          expect(response).to have_http_status(:unprocessable_content)
          expect(response.body).not_to include(value)
          expect(response.body).not_to include(secret)
        end
      end
    end

    context 'with a setting kept to the console' do
      let(:key) { 'proconnect_id_token_signature_check' }
      let(:value) { 'false' }

      it 'refuses the change' do
        expect { patch_update }.not_to(change { Setting.fetch(:proconnect_id_token_signature_check) })

        expect(response).to redirect_to(admin_settings_path)
      end
    end

    context 'when the admin impersonates someone' do
      before do
        post admin_impersonate_path, params: { impersonation: { email: create(:user).email, reason: 'Support' } }
      end

      it 'refuses the change' do
        expect { patch_update }.not_to(change { [Setting.fetch(:insee_calls_per_minute), AdminEvent.where(name: 'setting_updated').count] })

        expect(response).to redirect_to(admin_settings_path)
      end
    end

    context 'when user is not admin' do
      before { sign_in(create(:user)) }

      it_behaves_like 'an unauthorized access'
    end
  end

  describe 'GET /admin/reglages/:key/retirer-la-surcharge' do
    subject(:get_confirm_destroy) do
      get confirm_destroy_admin_setting_path(key)
      response
    end

    let(:key) { 'insee_password' }

    it { is_expected.to have_http_status(:ok) }

    it 'leaves the secret out of the page' do
      get_confirm_destroy

      expect(response.body).not_to include(secret)
    end

    context 'when the database does not override the setting' do
      let(:key) { 'insee_calls_per_minute' }

      it { is_expected.to redirect_to(admin_settings_path) }
    end
  end

  describe 'DELETE /admin/reglages/:key' do
    subject(:delete_destroy) do
      delete admin_setting_path('insee_calls_per_minute'), params: { setting: { reason: } }
      response
    end

    let(:reason) { 'Fin de l’incident' }

    before { Setting.set(:insee_calls_per_minute, '10') }

    it { is_expected.to redirect_to(admin_settings_path) }

    it 'gives the setting back to what it inherits and records why' do
      expect { delete_destroy }.to change { Setting.fetch(:insee_calls_per_minute) }.from(10).to(250)

      expect(AdminEvent.last).to have_attributes(name: 'setting_reset', admin:, reason: 'Fin de l’incident')
    end

    context 'without a reason' do
      let(:reason) { '' }

      it { is_expected.to have_http_status(:unprocessable_content) }

      it 'keeps the override' do
        expect { delete_destroy }.not_to(change { Setting.fetch(:insee_calls_per_minute) })
      end
    end
  end

  describe 'the wording of the settings' do
    it 'names and describes every declared setting' do
      Setting::Group.all.flat_map(&:entries).each do |entry|
        expect(I18n.exists?("admin.settings.keys.#{entry.key}.label", :fr)).to be(true), "no label for #{entry.key}"
        expect(I18n.exists?("admin.settings.keys.#{entry.key}.description", :fr)).to be(true), "no description for #{entry.key}"
      end
    end
  end
end
