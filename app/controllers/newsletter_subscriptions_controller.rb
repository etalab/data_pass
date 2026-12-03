class NewsletterSubscriptionsController < ApplicationController
  include Authentication

  allow_unauthenticated_access

  rate_limit to: 10,
    within: 1.minute,
    only: :create,
    store: Rails.application.config.x.public_rate_limit_store,
    with: -> { render_european_wallet_page(:rate_limited, status: :too_many_requests) }

  def show
    render_european_wallet_page(:confirmed)
  end

  def create
    result = SubscribeToNewsletter.call(email: subscription_params[:email], honeypot: params[:website])

    if result.success? || result.spam
      render_european_wallet_page(:requested)
    else
      @newsletter_subscription = result.subscription
      render_european_wallet_page(result.unavailable ? :unavailable : :invalid, status: :unprocessable_content)
    end
  end

  private

  def render_european_wallet_page(outcome, status: :ok)
    @newsletter_outcome = outcome
    render 'pages/european_wallet', status:, formats: [:html]
  end

  def subscription_params
    submitted = params[:newsletter_subscription]
    return {} unless submitted.is_a?(ActionController::Parameters)

    submitted.permit(:email)
  end

  def layout_name
    'wide_container'
  end

  def track_impersonation_action; end
end
