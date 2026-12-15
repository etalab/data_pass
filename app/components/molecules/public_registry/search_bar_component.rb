class Molecules::PublicRegistry::SearchBarComponent < ApplicationComponent
  INPUT_ID = 'public-registry-search'.freeze
  HINT_ID = 'public-registry-search-hint'.freeze
  SIZES = %i[md lg].freeze

  def initialize(url:, query: nil, origins: [], size: :md)
    raise ArgumentError, "size must be one of #{SIZES}" unless SIZES.include?(size)

    @url = url
    @query = query
    @origins = Molecules::PublicRegistry::Origin.normalize(origins)
    @size = size
  end

  attr_reader :url, :query, :origins

  def origins_value
    origins.join(',')
  end

  def form_classes
    class_names('fr-mb-3w' => !large?)
  end

  def bar_classes
    class_names('fr-search-bar', 'fr-search-bar--lg' => large?)
  end

  private

  def large?
    @size == :lg
  end
end
