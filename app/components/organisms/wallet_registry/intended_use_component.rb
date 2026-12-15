class Organisms::WalletRegistry::IntendedUseComponent < ApplicationComponent
  def initialize(form:, open:, focus: nil)
    @form = form
    @open = open
    @focus = focus
  end

  private

  attr_reader :form, :open, :focus

  delegate :authorization_request, to: :use

  def use
    form.object
  end

  def title_id
    form.field_id(:title)
  end

  def body_id
    form.field_id(:body)
  end

  def purpose_length
    use.purpose.to_s.length
  end

  def purpose_max_length
    WalletRegistry::IntendedUse::PURPOSE_MAX_LENGTH
  end

  def purpose_hint
    counter = tag.span(
      t('.fields.purpose.counter', count: purpose_length, max: purpose_max_length),
      class: ['wx-count', ('is-over' if purpose_length > purpose_max_length)], aria: { live: 'polite' }, data: { wallet_intended_uses_target: 'purposeCounter' }
    )

    safe_join([t('.fields.purpose.hint'), ' ', counter])
  end
end
