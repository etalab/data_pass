class Organisms::WalletRegistry::AttestationComponent < ApplicationComponent
  def initialize(form:, button_id:, open:, focused: false)
    @form = form
    @button_id = button_id
    @open = open
    @focused = focused
  end

  private

  attr_reader :form, :button_id, :open, :focused

  delegate :intended_use, to: :attestation
  delegate :authorization_request, to: :intended_use

  def attestation
    form.object
  end

  def collapse_id
    "#{button_id}-collapse"
  end

  def message_id
    "#{button_id}-messages"
  end

  def claim_ids
    @claim_ids ||= attestation.selected_claim_ids
  end

  def claim_error
    @claim_error ||= intended_use.claim_error_for(attestation)
  end

  def claims_field_name
    form.field_name(:selected_claim_ids, multiple: true)
  end

  def checked_count(group)
    group[:claims].count { |claim| claim_ids.include?(claim.id) }
  end

  def checkbox_id(claim)
    form.field_id(:claim, claim.identifier)
  end

  def claim_mentions(claim)
    mentions = []
    mentions << t(".presence.#{claim.requirement}") if claim.may_be_missing?
    mentions << t('.single_format', format_name: claim_format_label(claim)) if attestation.formats.size > claim.format_count
    mentions
  end

  def claim_format_label(claim)
    attestation.formats.find { |format| claim.path_for(format).present? }&.label
  end
end
