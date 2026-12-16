class Molecules::WalletRegistry::IntendedUseHeaderComponent < ApplicationComponent
  def self.title_dom_id(use) = "usage-#{use.id}-title"
  def self.totals_dom_id(use) = "usage-#{use.id}-totals"

  def initialize(use:, title_id:, body_id:, open:)
    @use = use
    @title_id = title_id
    @body_id = body_id
    @open = open
  end

  private

  attr_reader :use, :title_id, :body_id, :open
end
