module OmniAuth
  module FailureReporter
    SENTRY_REPORTED_TYPES = %i[invalid_id_token token_exchange_failed].freeze
    SENTRY_REPORTED_SIGN_IN_TYPES = %i[proconnect_error proconnect_refusal].freeze
    DIRIGEANT_VERIFICATION_PATH = '/verification-dirigeant'.freeze

    module_function

    def call(env)
      report(env)
      keep_return_to_as_origin(env)

      endpoint = OmniAuth::FailureEndpoint.new(env)
      Rails.env.development? ? endpoint.raise_out! : endpoint.redirect_to_failure
    end

    def report(env)
      details = failure_details(env)

      return Rails.logger.info("[OmniAuth] authentication failure #{details.to_json}") unless sentry_reported?(details)

      Rails.logger.warn("[OmniAuth] authentication failure #{details.to_json}")
      Sentry.capture_message('OmniAuth authentication failure', level: :warning, extra: details)
    end

    def sentry_reported?(details)
      type = details[:type]&.to_sym

      SENTRY_REPORTED_TYPES.include?(type) || (details[:strategy].to_s == 'proconnect' && SENTRY_REPORTED_SIGN_IN_TYPES.include?(type))
    end

    def keep_return_to_as_origin(env)
      return_to = env.dig('omniauth.params', 'return_to').presence
      return_to ||= DIRIGEANT_VERIFICATION_PATH if env.dig('omniauth.params', 'parcours') == 'dirigeant'

      env['omniauth.origin'] = return_to if return_to
    end

    def failure_details(env)
      {
        strategy: env['omniauth.error.strategy']&.name,
        type: env['omniauth.error.type'],
        error: env['omniauth.error']&.message
      }
    end
  end
end
