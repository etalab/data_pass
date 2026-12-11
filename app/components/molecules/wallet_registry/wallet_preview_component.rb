class Molecules::WalletRegistry::WalletPreviewComponent < ApplicationComponent
  include Molecules::WalletRegistry::IntendedUsesHelpers

  def initialize(authorization_request:, uses:, previewed_use: nil)
    @authorization_request = authorization_request
    @uses = uses
    @previewed_use = previewed_use || uses.first
  end

  private

  attr_reader :authorization_request, :uses, :previewed_use
end
