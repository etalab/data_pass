class Molecules::WalletRegistry::IntendedUseHeaderComponent < ApplicationComponent
  include Molecules::WalletRegistry::IntendedUsesHelpers

  def initialize(use:, title_id:, body_id:)
    @use = use
    @title_id = title_id
    @body_id = body_id
  end

  private

  attr_reader :use, :title_id, :body_id
end
