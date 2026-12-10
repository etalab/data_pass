class Molecules::PublicRegistry::AuthorizationTileComponent < ApplicationComponent
  SEPARATOR = ' · '.freeze

  def initialize(url:, entry:, origin:)
    @url = url
    @entry = entry
    @origin = Molecules::PublicRegistry::Origin.new(origin)
  end

  attr_reader :url

  def status_badge
    DsfrComponent::BadgeComponent.new(status: :success, size: :sm).with_content(t('public_registry.status.active'))
  end

  def origin_badge
    DsfrComponent::BadgeComponent.new(size: :sm, html_attributes: { class: origin.badge_classes }).with_content(origin.label)
  end

  private

  attr_reader :entry, :origin

  def title
    safe_join([displayed_denomination, screen_reader_only("#{SEPARATOR}#{entry.service}")])
  end

  def description
    safe_join(
      [
        screen_reader_only(t('.service_label')), entry.service, SEPARATOR,
        screen_reader_only(t('.provider_label')), entry.provider, SEPARATOR,
        validated_on, SEPARATOR,
        entry.number
      ]
    )
  end

  def validated_on
    return t('.validated_on_missing') if entry.validated_on.blank?

    t('.validated_on', date: l(entry.validated_on))
  end

  def displayed_denomination
    entry.denomination.presence || t('public_registry.not_provided')
  end

  def screen_reader_only(text)
    tag.span(text, class: 'fr-sr-only')
  end
end
