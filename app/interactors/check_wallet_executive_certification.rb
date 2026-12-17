class CheckWalletExecutiveCertification < ApplicationInteractor
  def call
    return fail_with_error(:wallet_executive_not_certified) unless executive_recertified?

    context.authorization_request.wallet_executive_recertification = :obtained
  end

  private

  def executive_recertified?
    context.authorization_request.wallet_submission_rules.executive_recertified_during?(context.submission_intent, context.user)
  end
end
