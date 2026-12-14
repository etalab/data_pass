class BrevoAPIClient
  class Error < StandardError; end
  class RejectedEmailError < Error; end

  BASE_URL = 'https://api.brevo.com/v3/'.freeze
  TIMEOUT_IN_SECONDS = 5

  def request_double_opt_in(email:, list_id:, template_id:, redirection_url:)
    connection.post(
      'contacts/doubleOptinConfirmation',
      { email:, includeListIds: [list_id], templateId: template_id, redirectionUrl: redirection_url },
    )
  rescue Faraday::Error => e
    raise error_without_request_details(e), cause: nil
  end

  private

  def error_without_request_details(faraday_error)
    case faraday_error
    when Faraday::BadRequestError then bad_request_error(faraday_error)
    when Faraday::TimeoutError then Error.new('Brevo n’a pas répondu dans le délai')
    when Faraday::ConnectionFailed then Error.new('Connexion à Brevo impossible')
    else Error.new("Brevo a échoué (#{faraday_error.response_status || faraday_error.class.name.demodulize})")
    end
  end

  def bad_request_error(faraday_error)
    error_class = rejected_email?(faraday_error) ? RejectedEmailError : Error

    error_class.new("Brevo a refusé la demande (400, #{brevo_error_code(faraday_error)})")
  end

  def rejected_email?(faraday_error)
    body = faraday_error.response_body

    body.is_a?(Hash) && body['code'] == 'invalid_parameter' && body['message'].to_s.match?(/\bemail\b/i)
  end

  def brevo_error_code(faraday_error)
    body = faraday_error.response_body

    body.is_a?(Hash) ? body['code'] : 'sans code'
  end

  def connection
    @connection ||= Faraday.new(url: BASE_URL, headers: { 'api-key' => Setting.fetch(:brevo_api_key).to_s }) do |conn|
      conn.request :json
      conn.response :raise_error
      conn.response :json, content_type: /\bjson$/
      conn.options.timeout = TIMEOUT_IN_SECONDS
    end
  end
end
