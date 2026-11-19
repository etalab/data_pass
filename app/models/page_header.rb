class PageHeader
  include Rails.application.routes.url_helpers

  attr_reader :definition

  def initialize(signed_in:, subdomain:, definition:, provider_logo_requested: false)
    @signed_in = signed_in
    @subdomain = subdomain
    @definition = definition
    @provider_logo_requested = provider_logo_requested
  end

  def title
    subdomain&.title.presence || I18n.t('layouts.header.title')
  end

  def tagline
    return subdomain.tagline if subdomain&.tagline.present?
    return I18n.t('layouts.header.public_tagline') if public? || wallet_registry?

    I18n.t('layouts.header.tagline')
  end

  def public?
    !signed_in && subdomain.nil?
  end

  def provider_logo?
    definition.present? && provider_logo_requested && !wallet_registry?
  end

  def tools_partial
    return if public? && wallet_registry?
    return 'layouts/header/public_tools' if public?

    'layouts/header/tools'
  end

  def menu_links
    return [] unless public?
    return [] if wallet_registry?

    [
      { label: I18n.t('layouts.header.menu.public.home'), path: root_path },
      { label: I18n.t('layouts.header.menu.public.european_wallet'), path: european_wallet_page_path }
    ]
  end

  private

  attr_reader :signed_in, :subdomain, :provider_logo_requested

  def wallet_registry?
    definition.present? && definition.wallet_registry?
  end
end
