class Molecules::PublicRegistry::OriginFilterComponent < ApplicationComponent
  TITLE_ID = 'public-registry-origin'.freeze

  def initialize(url:, origins: [], query: nil)
    @url = url
    @origins = Molecules::PublicRegistry::Origin.normalize(origins)
    @query = query
  end

  attr_reader :url, :origins, :query

  def tag_for(value)
    DsfrComponent::TagComponent.new(
      title: Molecules::PublicRegistry::Origin.new(value).label,
      size: :sm,
      selected: origins.include?(value),
      html_attributes: { type: 'submit', name: 'origine', value: value_after_click(value) }
    )
  end

  private

  def value_after_click(value)
    toggled = origins.include?(value) ? origins - [value] : origins + [value]
    Molecules::PublicRegistry::Origin.normalize(toggled).join(',')
  end
end
