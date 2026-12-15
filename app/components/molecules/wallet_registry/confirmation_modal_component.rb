class Molecules::WalletRegistry::ConfirmationModalComponent < ApplicationComponent
  def self.delete_use(use:)
    new(
      modal_id: "wallet-delete-use-#{use.id}",
      url: use.decorate.path,
      wording_key: 'delete_use_modal',
      interpolations: { title: { name: use.display_name }, detail: { count: use.claim_count } }
    )
  end

  def self.remove_attestation(use:, attestation:, claim_count:)
    new(
      modal_id: "wallet-remove-attestation-#{use.id}-#{attestation.rulebook_id}",
      url: use.decorate.rulebook_path(attestation.rulebook_id),
      wording_key: 'remove_attestation_modal',
      interpolations: { title: { name: attestation.name }, detail: { count: claim_count, use_name: use.display_name } }
    )
  end

  def initialize(modal_id:, url:, wording_key:, interpolations: {})
    @modal_id = modal_id
    @url = url
    @wording_key = wording_key
    @interpolations = interpolations
  end

  private

  attr_reader :modal_id, :url

  def wording(key)
    t(".#{@wording_key}.#{key}", **@interpolations.fetch(key, {}))
  end
end
