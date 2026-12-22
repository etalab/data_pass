class RegistreWalletNotifier < BaseNotifier
  def submit(_params)
    notification_policy.deliver('applicant_submit_receipt') do
      WalletRegistryMailer.with(authorization_request:).request_received.deliver_later
    end
    notification_policy.deliver('instructors_new_request') do
      WalletRegistryMailer.with(authorization_request:).new_request_to_verify.deliver_later
    end
  end

  def approve(_params)
    notification_policy.deliver('applicant_approval') do
      WalletRegistryMailer.with(authorization_request:).registration.deliver_later
    end

    notification_policy.deliver('gdpr_contacts_approval') do
      WalletRegistryMailer.with(authorization_request:).registration_to_data_protection_officer.deliver_later
    end
  end
end
