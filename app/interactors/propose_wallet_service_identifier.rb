class ProposeWalletServiceIdentifier < ApplicationInteractor
  def call
    return unless authorization_request.is_a?(AuthorizationRequest::RegistreWallet)
    return if proposal.nil? || proposal == submitted_identifier

    context.authorization_request_params = authorization_request_params.merge(wallet_service_identifier: proposal)
    context.wallet_service_identifier_proposed = true
  end

  private

  delegate :authorization_request, :authorization_request_params, to: :context, private: true

  def proposal
    @proposal ||= Wallet::ServiceIdentifier.proposal(
      name: authorization_request_params.fetch(:wallet_service_name, authorization_request.wallet_service_name),
      former_name: authorization_request.wallet_service_name,
      identifier: submitted_identifier
    )
  end

  def submitted_identifier
    authorization_request_params.fetch(:wallet_service_identifier, authorization_request.wallet_service_identifier)
  end
end
