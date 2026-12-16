class NewsletterSettings
  PRODUCTION_BREVO_IDS = { list_id: 3, template_id: 2 }.freeze
  TEST_BREVO_IDS = { list_id: 4, template_id: 1 }.freeze

  def self.double_opt_in_params
    brevo_ids = Rails.env.production? ? PRODUCTION_BREVO_IDS : TEST_BREVO_IDS

    brevo_ids.merge(redirection_url:)
  end

  def self.redirection_url
    confirmation_path = Rails.application.routes.url_helpers.newsletter_subscription_confirmation_path

    "#{host}#{confirmation_path}"
  end

  def self.host
    case Rails.env
    when 'production'
      'https://datapass.api.gouv.fr'
    when 'test', 'development'
      'http://localhost:3000'
    else
      "https://#{Rails.env}.datapass.api.gouv.fr"
    end
  end
end
