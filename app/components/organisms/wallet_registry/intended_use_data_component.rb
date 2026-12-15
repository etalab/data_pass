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

  def rulebook_focus_key(requested_rulebook)
    "rulebook_#{requested_rulebook.rulebook_id}"
  end

  def open_rulebook
    @open_rulebook ||= use.active_requested_rulebooks.find { |requested_rulebook| focus?(rulebook_focus_key(requested_rulebook)) } ||
                       use.active_requested_rulebooks.find { |requested_rulebook| requested_rulebook.errors.any? } ||
                       use.active_requested_rulebooks.first
  end

  def rulebooks_error
    @rulebooks_error ||= use.errors.where(:requested_rulebooks, :blank).first
  end

  def add_button_id
    form.field_id(:requested_rulebooks)
  end

  def catalog_url
    use.decorate.rulebooks_path
  end

  def add_button_attributes
    {
      id: add_button_id,
      aria: { controls: 'main-modal', describedby: ("#{add_button_id}-messages" if rulebooks_error) },
      data: { fr_opened: 'false', turbo_frame: 'main-modal-content' },
      autofocus: focus?('add_rulebook')
    }
  end
end
