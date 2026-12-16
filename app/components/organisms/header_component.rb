class Organisms::HeaderComponent < ApplicationComponent
  def initialize(signed_in:, subdomain:, definition:, provider_logo_requested: false)
    @signed_in = signed_in
    @subdomain = subdomain
    @definition = definition
    @provider_logo_requested = provider_logo_requested
  end

  private

  attr_reader :signed_in, :subdomain, :definition, :provider_logo_requested

  def title
    subdomain&.title.presence || t('layouts.header.title')
  end

  def tagline
    return subdomain.tagline if subdomain&.tagline.present?
    return t('layouts.header.public_tagline') if public? || wallet_registry_open?

    t('layouts.header.tagline')
  end

  def provider_logo?
    definition.present? && provider_logo_requested && !wallet_registry?
  end

  def tools_partial
    return if public? && wallet_registry?

    public? ? 'layouts/header/public_tools' : 'layouts/header/tools'
  end

  def menu_links
    return [] unless public?
    return [] if wallet_registry?

    [
      { label: t('layouts.header.menu.public.home'), path: root_path },
      { label: t('layouts.header.menu.public.european_wallet'), path: european_wallet_page_path }
    ]
  end

  def instruction_menu
    Atoms::InstructorMenuComponent.new(
      show_drafts: policy(%i[instruction instructor_draft_request]).enabled?,
      show_templates: policy(%i[instruction message_template]).index?,
      show_user_rights: policy(%i[instruction user_right]).index?,
      show_definitions: helpers.authorization_definitions_feature_enabled? && policy(%i[instruction authorization_definition]).index?
    )
  end

  def instruction_page?
    helpers.namespace?(:instruction)
  end

  def public?
    !signed_in && subdomain.nil?
  end

  def wallet_registry_open?
    FeatureFlag.enabled?(:registre_wallet)
  end

  def wallet_registry?
    definition.present? && definition.wallet_registry?
  end
end
