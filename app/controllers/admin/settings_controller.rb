class Admin::SettingsController < AdminController
  before_action :set_entry, except: :index
  before_action :authorize_setting!
  before_action :refuse_while_impersonating!, only: %i[update destroy]

  rescue_from Pundit::NotAuthorizedError, with: :setting_not_authorized

  helper_method :history

  def index
    @groups = Setting::Group.all
    @last_change_by_key = Setting::Journal.last_change_by_key
  end

  def edit
    @change = Setting::Change.new(entry: @entry, value: @entry.prefilled_value)
  end

  def update
    @change = Setting::Change.new(entry: @entry, **change_params)

    if Admin::UpdateSetting.call(admin: true_user, setting_change: @change).success?
      redirect_after(:update)
    else
      render :edit, status: :unprocessable_content
    end
  end

  def confirm_destroy
    @change = Setting::Change.new(entry: @entry)
  end

  def destroy
    @change = Setting::Change.new(entry: @entry, reason: change_params[:reason])

    if Admin::ResetSetting.call(admin: true_user, setting_change: @change).success?
      redirect_after(:destroy)
    else
      render :confirm_destroy, status: :unprocessable_content
    end
  end

  private

  def set_entry
    @entry = Setting::Entry.new(params.expect(:key))
  rescue Setting::UnknownKeyError
    raise ActiveRecord::RecordNotFound
  end

  def change_params
    params.expect(setting: %i[value reason]).to_h.symbolize_keys
  end

  def history
    @history ||= Setting::Journal.of(@entry.key)
  end

  def redirect_after(action)
    success_message(title: t("admin.settings.#{action}.success", name: helpers.setting_label(@entry)))

    redirect_to admin_settings_path, status: :see_other
  end

  def authorize_setting!
    authorize(@entry || Setting::Entry)
  end

  def pundit_user
    UserContext.new(true_user, request.host, authentication_session: session[:user_id])
  end

  def refuse_while_impersonating!
    return unless impersonating?

    refuse_with(:impersonating)
  end

  def setting_not_authorized
    refuse_with(:not_authorized)
  end

  def refuse_with(reason)
    flash[:error] = { title: t("admin.settings.refusals.#{reason}") }

    redirect_to admin_settings_path
  end
end
