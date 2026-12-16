class Molecules::WalletRegistry::ConfirmationModalComponent < ApplicationComponent
  def self.delete_use(use:)
    new(
      modal_id: "wallet-delete-use-#{use.id}",
      url: use.decorate.path,
      wording_key: 'delete_use_modal',
      interpolations: { title: { name: use.display_name }, detail: { totals: use.decorate.totals } }
    )
  end

  def self.remove_rulebook(use:, requested_rulebook:, claim_count:)
    new(
      modal_id: "wallet-remove-rulebook-#{use.id}-#{requested_rulebook.rulebook_id}",
      url: use.decorate.rulebook_path(requested_rulebook.rulebook_id),
      wording_key: 'remove_rulebook_modal',
      interpolations: { title: { name: requested_rulebook.name }, detail: { count: claim_count, use_name: use.display_name } }
    )
  end

  def initialize(modal_id:, url:, wording_key:, interpolations: {})
    @modal_id = modal_id
    @url = url
    @wording_key = wording_key
    @interpolations = interpolations
  end

  def title_dom_id = "#{modal_id}-title"

  def detail_dom_id = "#{modal_id}-detail"

  def title = wording(:title)

  def detail = wording(:detail)

  private

  attr_reader :modal_id, :url

  def wording(key)
    I18n.t("molecules.wallet_registry.confirmation_modal_component.#{@wording_key}.#{key}", **@interpolations.fetch(key, {}))
  end
end
