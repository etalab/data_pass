class CheckWalletPendingRecertification < ApplicationInteractor
  def call
    return if pending_recertification&.valid_for?(authorization_request: context.authorization_request, user: context.user, nonce: context.nonce)

    fail_with_error(:wallet_pending_recertification_invalid)
  end

  private

  def pending_recertification
    context.pending_recertification
  end
end
