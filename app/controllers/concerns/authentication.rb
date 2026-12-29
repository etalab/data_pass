module Authentication
  extend ActiveSupport::Concern
  include ImpersonationTrackingManagement
  include SessionLifecycle

  included do
    before_action :authenticate_user!
    before_action :identify_user_on_error_tracking_system

    helper_method :current_user, :current_organization, :user_signed_in?, :latest_identity_provider if respond_to?(:helper_method)
  end

  class_methods do
    def allow_unauthenticated_access(**)
      skip_before_action(:authenticate_user!, **)
      skip_before_action(:identify_user_on_error_tracking_system, **)
    end

    alias_method :api_mode!, :allow_unauthenticated_access
  end

  def sign_in_path = connexion_path
  def sign_out_path = root_path
  def after_sign_in_path = dashboard_path

  def sign_in(user, identity_federator:, identity_provider_uid:)
    rotate_session

    session[:user_id] = {
      value: user.id,
      expires_at: SESSION_MAX_DURATION.from_now,
      max_duration: SESSION_MAX_DURATION.to_i,
      identity_federator:,
      identity_provider_uid:,
    }

    @current_user = user
  end

  def ensure_not_banned!(user)
    raise ApplicationController::BannedUserError if user.banned?
  end

  def ensure_signed_in_user_not_banned!
    ensure_not_banned!(current_user) if user_signed_in?
  end

  def sign_out
    session.delete(:user_id)
    @current_user = nil
  end

  def current_identity_federator
    user_id_session&.fetch('identity_federator', 'mon_compte_pro')
  end

  def latest_identity_provider
    IdentityProvider.find(user_id_session&.fetch('identity_provider_uid', nil))
  end

  def authenticate_user!
    if user_signed_in?
      ensure_not_banned!(current_user)

      return
    end

    redirect_to_sign_in
  end

  def user_signed_in?
    valid_user_session? &&
      current_user.present?
  end

  def redirect_to_sign_in
    info_message(title: t('sessions.authenticate_user.session_expired')) if session_expired?
    save_redirect_path
    redirect_to sign_in_path
  end

  def redirect_to_sign_in_with_error(title, description: nil)
    flash[:error] = { 'title' => title, 'description' => description }.compact
    redirect_to sign_in_path
  end

  def save_redirect_path
    session[:return_to_after_sign_in] = request.url
  end

  def current_user
    if instance_variable_defined?(:@current_user)
      @current_user
    else
      @current_user = User.find_by(id: user_id_session.try(:[], 'value'))
    end
  end

  def current_organization
    @current_organization ||= current_user&.current_organization
  end

  def identify_user_on_error_tracking_system
    return unless user_signed_in?

    Sentry.set_user(id: current_user.id)
  end

  def current_impersonation
    return unless impersonating?

    @current_impersonation ||= Impersonation
      .active
      .where(
        user: current_user,
        admin: true_user
      ).last
  end

  def impersonating?
    return false unless defined?(cookies)

    impersonating = cookies[:impersonation_id].present?

    stop_impersonating_user unless impersonating

    impersonating
  end

  def stop_impersonating_user
    session.delete(:impersonated_user_id)
  end
end
