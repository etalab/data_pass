module HeaderHelper
  def header_title
    return registered_subdomain.title if registered_subdomain? && registered_subdomain.title.present?

    t('layouts.header.title')
  end

  def header_tagline
    return registered_subdomain.tagline if registered_subdomain? && registered_subdomain.tagline.present?
    return t('layouts.header.public_tagline') if public_header? || wallet_registry_page?

    t('layouts.header.tagline')
  end

  def header_tools_partial
    return if public_header? && wallet_registry_page?

    public_header? ? 'layouts/header/public_tools' : 'layouts/header/tools'
  end

  def public_menu_links
    return [] if wallet_registry_page?

    [
      { label: t('layouts.header.menu.public.home'), path: root_path },
      { label: t('layouts.header.menu.public.european_wallet'), path: european_wallet_page_path }
    ]
  end

  def wallet_registry_page?
    displayed_definition.present? && displayed_definition.wallet_registry?
  end
end
