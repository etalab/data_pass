class SubscribeToNewsletter < ApplicationOrganizer
  organize RejectHoneypotSubmission,
    ValidateNewsletterSubscription,
    RequestNewsletterDoubleOptIn
end
