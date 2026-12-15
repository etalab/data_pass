class Molecules::WalletRegistry::RequestedRulebooksSummaryComponent < ApplicationComponent
  def self.dom_id(use) = "wallet-card-summary-#{use.id}"

  def initialize(use:)
    @use = use
  end

  private

  attr_reader :use

  def claim_labels(claims)
    claims.map { |claim| claim.label.downcase }.join(', ')
  end
end
