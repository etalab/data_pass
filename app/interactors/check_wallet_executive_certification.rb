class CheckWalletExecutiveCertification < ApplicationInteractor
  def call
    return fail_with_error(:wallet_executive_not_certified) unless context.submission_intent.certified?

    context.authorization_request.wallet_executive_recertification = :obtained
  end
end
