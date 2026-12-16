class Molecules::WalletRegistry::CatalogRulebookComponent < ApplicationComponent
  def initialize(authorization_request:, use:, rulebook:, embedded:)
    @authorization_request = authorization_request
    @use = use
    @rulebook = rulebook
    @embedded = embedded
  end

  private

  attr_reader :authorization_request, :use, :rulebook, :embedded

  def already_added?
    use.rulebook_for(rulebook.id).present?
  end

  def add_label
    safe_join([t('.add'), tag.span(" #{rulebook.name}", class: 'fr-sr-only')])
  end
end
