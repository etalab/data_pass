class Molecules::WalletRegistry::WalletPreviewComponent < ApplicationComponent
  def self.option_dom_id(use) = "wallet-preview-use-#{use.id}"

  def initialize(authorization_request:, uses:, previewed_use: nil)
    @authorization_request = authorization_request
    @uses = uses
    @previewed_use = previewed_use || uses.first
  end

  private

  attr_reader :authorization_request, :uses, :previewed_use
end
