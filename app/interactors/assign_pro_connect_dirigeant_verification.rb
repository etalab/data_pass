class AssignProConnectDirigeantVerification < ApplicationInteractor
  def call
    context.verification = {
      **certified_identity,
      acr: extra['acr'],
      amr: extra['amr'],
      verified_at: Time.zone.now,
      **pro_connect_session
    }
  end

  private

  def certified_identity
    {
      siren: context.organization.siret.first(9),
      siret: extra.dig('raw_info', 'siret'),
      sub: payload['uid']
    }
  end

  def pro_connect_session
    {
      pro_connect_session_id: extra['sid'],
      identity_provider_id: extra.dig('raw_info', 'idp_id'),
      authenticated_at:
    }
  end

  def authenticated_at
    Time.zone.at(extra['auth_time'].to_i) if extra['auth_time'].present?
  end

  def extra
    payload['extra'] || {}
  end

  def payload
    context.pro_connect_omniauth_payload
  end
end
