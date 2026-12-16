class CopyWalletRulebookFormatsToIntendedUses < ApplicationInteractor
  def call
    return unless authorization_request.is_a?(AuthorizationRequest::RegistreWallet)

    authorization_request.active_wallet_intended_uses.each(&:copy_formats)
  end

  delegate :authorization_request, to: :context, private: true
end
