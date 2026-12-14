class Organisms::PublicRegistry::BannerComponent < ApplicationComponent
  def initialize(lead:, url:, query: nil, origins: [])
    @lead = lead
    @url = url
    @query = query
    @origins = origins
  end

  attr_reader :lead

  def search_bar
    Molecules::PublicRegistry::SearchBarComponent.new(url: @url, query: @query, origins: @origins, size: :lg)
  end
end
