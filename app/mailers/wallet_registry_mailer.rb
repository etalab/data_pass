class WalletRegistryMailer < ApplicationMailer
  def new_request_to_verify
    @authorization_request = params[:authorization_request].decorate
    @due_date = WalletRegistry::VerificationDeadline.new(submitted_at: @authorization_request.last_submitted_at).due_date

    mail(
      to: Setting.fetch(:wallet_registry_notification_email),
      subject: t('.subject', authorization_request_id: @authorization_request.formatted_id)
    )
  end

  def registration
    prepare_registration

    mail(to: @authorization_request.applicant.email, subject: t('.subject'))
  end

  def registration_to_data_protection_officer
    prepare_registration

    mail(to: @authorization_request.wallet_data_protection_officer_email, subject: t('.subject'))
  end

  private

  def prepare_registration
    @authorization_request = params[:authorization_request].decorate
    @support_email = @authorization_request.definition.support_email
  end
end
