class Organisms::WalletRegistry::AttestationComponent < ApplicationComponent
  def self.count_dom_id(attestation) = "attestation-#{attestation.id}-count"
  def self.group_count_dom_id(attestation, group_index) = "attestation-#{attestation.id}-group-#{group_index}-count"

  def initialize(form:, open:, focused: false)
    @form = form
    @open = open
    @focused = focused
  end

  private

  attr_reader :form, :open, :focused

  delegate :intended_use, to: :attestation
  def attestation
    form.object
  end

  def button_id
    form.field_id(:requested_claims)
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
    @claim_error ||= attestation.errors.where(:requested_claims, :blank).first
  end

  def claims_field_name
    form.field_name(:selected_claim_ids, multiple: true)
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
