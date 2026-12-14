class Organisms::WalletRegistry::CatalogComponent < ApplicationComponent
  RESULTS_FRAME_ID = 'wallet-catalog-results'.freeze

  include Molecules::WalletRegistry::IntendedUsesHelpers

  def initialize(authorization_request:, use:, rulebooks:, query:, embedded:)
    @authorization_request = authorization_request
    @use = use
    @rulebooks = rulebooks
    @query = query
    @embedded = embedded
  end

  private

  attr_reader :authorization_request, :use, :rulebooks, :query, :embedded

  def count_text
    wallet_intended_uses_t('catalog.count', count: rulebooks.size)
  end

  def catalog_url
    authorization_request_form_wallet_rulebooks_path(form_uid: authorization_request.form_uid, authorization_request_id: authorization_request.id, intended_use_id: use.id)
  end

  def back_url
    authorization_request_form_build_path(form_uid: authorization_request.form_uid, authorization_request_id: authorization_request.id, id: t('wicked.wallet_intended_uses'), ouverte: use.id, focus: 'add_attestation', anchor: 'wallet-intended-uses')
  end

  def search_form_data
    embedded ? { turbo_frame: RESULTS_FRAME_ID, wallet_catalog_target: 'form' } : {}
  end
end
