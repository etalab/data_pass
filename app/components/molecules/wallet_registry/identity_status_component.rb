class Molecules::WalletRegistry::IdentityStatusComponent < ApplicationComponent
  I18N_SCOPE = 'authorization_request_forms.registre_wallet.wallet_organization'.freeze

  def initialize(authorization_request:, can_retry: false)
    @authorization_request = authorization_request
    @can_retry = can_retry
  end

  private

  attr_reader :authorization_request

  def retry_reason
    authorization_request.wallet_identity_retry_reason
  end

  def retry_button?
    @can_retry
  end

  def panel_title
    wording('sirene_unavailable.panel_title') if source == :sirene_unavailable
  end

  def non_diffusible_notice?
    source == :non_diffusible && !authorization_request.wallet_identity_address_missing?
  end

  def insee_correction_hint?
    %i[sirene non_diffusible].include?(source)
  end

  def source
    authorization_request.wallet_identity_source
  end

  def wording(key)
    t("#{I18N_SCOPE}.#{key}")
  end
end
