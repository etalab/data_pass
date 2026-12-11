class Molecules::WalletRegistry::WalletPreviewScreenComponent < ApplicationComponent
  include Molecules::WalletRegistry::IntendedUsesHelpers

  def initialize(authorization_request:, use:)
    @authorization_request = authorization_request
    @use = use
  end

  private

  attr_reader :authorization_request, :use

  def service_name
    authorization_request.wallet_service_name.presence || t('authorization_request_forms.registre_wallet.wallet_service.preview.placeholder')
  end

  def privacy_policy
    label = wallet_intended_uses_t('preview.privacy_policy')
    url = use.effective_privacy_policy_url
    return label unless url.present? && WalletRegistry::IntendedUse::HTTPS_URL_FORMAT.match?(url)

    link_to(url, target: '_blank', rel: 'noopener', title: wallet_intended_uses_t('preview.privacy_policy_title')) do
      safe_join([label, tag.span(wallet_intended_uses_t('new_window'), class: 'fr-sr-only')])
    end
  end
end
