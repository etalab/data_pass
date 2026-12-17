class CheckWalletExecutiveRecertification < ApplicationInteractor
  def call
    return fail_with_error(:wallet_executive_not_certified) unless context.pending_recertification.certified?

    context.authorization_request.wallet_executive_recertification = :obtained
  end
end
