class Molecules::FormErrorSummaryComponent < ApplicationComponent
  INTERPOLATED_OPTIONS = %i[count use_name attestation_name contact].freeze

  def initialize(record:, field_ids: {})
    @record = record
    @field_ids = field_ids
  end

  def render?
    record.errors.any?
  end

  private

  attr_reader :record, :field_ids

  def errors
    record.errors.uniq(&:attribute)
  end

  def title
    t('.title', count: errors.size)
  end

  def anchor_for(error)
    "##{field_ids.fetch(error.attribute) { "#{record.model_name.param_key}_#{error.attribute}" }}"
  end

  def summary_for(error)
    model = record.model_name.element
    options = interpolation_options(error)
    key = error_key(error)

    if I18n.exists?("molecules.form_error_summary_component.messages.#{model}.#{error.attribute}.#{key}")
      I18n.t("molecules.form_error_summary_component.messages.#{model}.#{error.attribute}.#{key}", **options)
    else
      I18n.t("molecules.form_error_summary_component.messages.#{model}.#{key}", **options, default: error.full_message)
    end
  end

  def error_key(error)
    error.options[:message].is_a?(Symbol) ? error.options[:message] : error.type
  end

  def interpolation_options(error)
    error.options.slice(*INTERPOLATED_OPTIONS).merge(attribute: error.base.class.human_attribute_name(error.attribute))
  end
end
