require 'rails_helper'

RSpec.describe RegistreWalletNotifier do
  subject(:submit) do
    perform_enqueued_jobs do
      DeliverAuthorizationRequestNotification.call(authorization_request:, state_machine_event: :submit)
    end
  end

  include ActiveJob::TestHelper

  let(:authorization_request) { create(:authorization_request, :registre_wallet, state: 'submitted', last_submitted_at: Time.zone.parse('2026-10-14 10:00')) }

  before do
    create(:user, :wallet_verifier)
    create(:user, roles: %w[dinum:*:instructor])
    ActionMailer::Base.deliveries.clear
  end

  it 'sends the receipt to the applicant and the request to verify to the registry mailbox, nothing else' do
    submit

    expect(ActionMailer::Base.deliveries.map(&:to)).to contain_exactly([authorization_request.applicant.email], %w[datapass@api.gouv.fr])
  end

  it 'follows the configured registry address' do
    Setting.set(:wallet_registry_notification_email, 'bureau-wallet@yopmail.com')

    submit

    expect(ActionMailer::Base.deliveries.map(&:to)).to contain_exactly([authorization_request.applicant.email], %w[bureau-wallet@yopmail.com])
  end
end
