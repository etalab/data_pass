class Organisms::WalletRegistry::IntendedUseDataComponent < ApplicationComponent
  def self.totals_dom_id(use) = "usage-#{use.id}-data-totals"

  def initialize(form:, focus_key: nil)
    @form = form
    @focus_key = focus_key
  end

  private

  attr_reader :form

  def use
    form.object
  end

  def focus?(key)
    @focus_key.present? && @focus_key == key
  end

  def attestation_focus_key(attestation)
    "attestation_#{attestation.rulebook_id}"
  end

  def open_attestation
    @open_attestation ||= use.rulebooks.find { |attestation| focus?(attestation_focus_key(attestation)) } ||
                          use.rulebooks.find { |attestation| attestation.errors.any? } ||
                          use.rulebooks.first
  end

  def attestations_error
    @attestations_error ||= use.errors.where(:rulebooks, :blank).first
  end

  def add_button_id
    form.field_id(:rulebooks)
  end

  def catalog_url
    use.decorate.rulebooks_path
  end

  def add_button_attributes
    {
      id: add_button_id,
      aria: { controls: 'main-modal', describedby: ("#{add_button_id}-messages" if attestations_error) },
      data: { fr_opened: 'false', turbo_frame: 'main-modal-content' },
      autofocus: focus?('add_attestation')
    }
  end
end
