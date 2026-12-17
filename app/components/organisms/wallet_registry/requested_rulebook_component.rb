class Organisms::WalletRegistry::RequestedRulebookComponent < ApplicationComponent
  def self.count_dom_id(requested_rulebook) = "rulebook-#{requested_rulebook.id}-count"
  def self.group_count_dom_id(requested_rulebook, group_index) = "rulebook-#{requested_rulebook.id}-group-#{group_index}-count"

  def initialize(form:, open:, focused: false)
    @form = form
    @open = open
    @focused = focused
  end

  private

  attr_reader :form, :open, :focused

  delegate :intended_use, to: :requested_rulebook
  def requested_rulebook
    form.object
  end

  def just_added?
    open && focused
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
    @claim_ids ||= requested_rulebook.claim_ids
  end

  def claim_error
    @claim_error ||= requested_rulebook.errors.where(:requested_claims, :blank).first
  end

  def claims_field_name
    form.field_name(:claim_ids, multiple: true)
  end

  def checkbox_id(claim)
    form.field_id(:claim, claim.identifier)
  end

  def claim_mentions(claim)
    mentions = []
    mentions << t(".presence.#{claim.requirement}") if claim.may_be_missing?
    mentions << t('.single_format', format_name: claim_format_label(claim)) if requested_rulebook.formats.size > formats_of(claim).size
    mentions
  end

  def claim_format_label(claim)
    formats_of(claim).first&.label
  end

  def formats_of(claim)
    requested_rulebook.formats.select { |format| format.path_of(claim).present? }
  end
end
