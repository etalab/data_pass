class FormPrefillCredential
  def self.fetch(key, placeholder:)
    value = Rails.application.credentials[key]
    return value if value.present?
    return placeholder unless Rails.env.production?

    Sentry.capture_message("Identifiant manquant pour préremplir un formulaire : #{key}", level: :error)
    nil
  end
end
