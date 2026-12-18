class CheckAuthorizationRequestTransferable < ApplicationInteractor
  def call
    return if context.authorization_request.transferable?

    context.fail!(error: :authorization_request_not_transferable)
  end
end
