class ValidateNewsletterSubscription < ApplicationInteractor
  def call
    context.subscription = NewsletterSubscription.new(email: context.email.to_s.strip)

    context.fail!(invalid: true) if context.subscription.invalid?
  end
end
