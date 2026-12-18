class CheckProConnectDirigeantSession < ApplicationInteractor
  def call
    return if pro_connect_session_id.present?

    context.fail!(error: :proconnect_session_missing)
  end

  private

  def pro_connect_session_id
    context.pro_connect_omniauth_payload.dig('extra', 'sid')
  end
end
