class RequestNewsletterDoubleOptIn < ApplicationInteractor
  def call
    BrevoAPIClient.new.request_double_opt_in(
      email: context.subscription.email,
      **NewsletterSettings.double_opt_in_params,
    )
  rescue BrevoAPIClient::RejectedEmailError => e
    reject_email(e)
  rescue BrevoAPIClient::Error => e
    report_unavailable_brevo(e)
  end

  private

  def reject_email(error)
    Rails.logger.warn("[newsletter-subscription] #{error.message}")
    context.subscription.errors.add(:email, :invalid)
    context.fail!(invalid: true)
  end

  def report_unavailable_brevo(error)
    Sentry.capture_exception(error)
    context.fail!(unavailable: true)
  end
end
