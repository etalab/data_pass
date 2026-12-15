class Organisms::WalletRegistry::IntendedUseComponent < ApplicationComponent
  def initialize(form:, open:, focus: nil)
    @form = form
    @open = open
    @focus = focus
  end

  private

  attr_reader :form, :open, :focus

  def use
    form.object
  end

  def title_id
    Molecules::WalletRegistry::IntendedUseHeaderComponent.title_dom_id(use)
  end

  def body_id
    form.field_id(:body)
  end

  def purpose_counter_id
    form.field_id(:purpose, :counter)
  end

  def purpose_length
    use.purpose.to_s.length
  end

  def purpose_max_length
    WalletRegistry::IntendedUse::PURPOSE_MAX_LENGTH
  end

  def purpose_hint
    counter = tag.span(
      t('.fields.purpose.counter_html', count: tag.span(purpose_length, data: { count: true }), max: purpose_max_length),
      class: ['wx-count', ('is-over' if purpose_length > purpose_max_length)], aria: { live: 'polite' }, id: purpose_counter_id
    )

    safe_join([t('.fields.purpose.hint'), ' ', counter])
  end
end
