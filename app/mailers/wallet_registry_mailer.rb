class WalletRegistryMailer < ApplicationMailer
  def new_request_to_verify
    @authorization_request = params[:authorization_request].decorate
    @due_date = WalletRegistry::VerificationDeadline.new(submitted_at: @authorization_request.last_submitted_at).due_date

    mail(
      to: Setting.fetch(:wallet_registry_notification_email),
      subject: t('.subject', authorization_request_id: @authorization_request.formatted_id)
    )
  end
end
