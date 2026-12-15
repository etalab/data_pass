class Molecules::FormErrorSummaryComponent < ApplicationComponent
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
    record.errors.uniq { |error| [error.attribute, nested_records(error)] }
  end

  def title
    t('.title', count: errors.size)
  end

  def anchor_for(error)
    return "##{nested_field_id(error)}" if error.is_a?(ActiveModel::NestedError)

    "##{field_ids.fetch(error.attribute) { "#{record.model_name.param_key}_#{error.attribute}" }}"
  end

  def summary_for(error)
    error.is_a?(ActiveModel::NestedError) ? nested_summary_for(error) : own_summary_for(error)
  end

  def own_summary_for(error)
    attribute = error.base.class.human_attribute_name(error.attribute)
    key = error_key(error)

    if I18n.exists?("molecules.form_error_summary_component.messages.#{model_key}.#{error.attribute}.#{key}")
      I18n.t("molecules.form_error_summary_component.messages.#{model_key}.#{error.attribute}.#{key}", attribute:, **error.options.slice(:count))
    else
      I18n.t("molecules.form_error_summary_component.messages.#{model_key}.#{key}", attribute:, default: error.full_message)
    end
  end

  def model_key
    record.model_name.element
  end

  def nested_summary_for(error)
    innermost = innermost_error(error)
    association = nested_levels(error).first.first.singularize

    I18n.t(
      "molecules.form_error_summary_component.messages.#{model_key}.#{association}_#{innermost.attribute}_#{error_key(innermost)}",
      **nested_record_names(error), **innermost.options.slice(:count), default: innermost.full_message
    )
  end

  def nested_field_id(error)
    path = nested_levels(error).flat_map { |association, nested_record| [association, 'attributes', nested_record.id] }

    [record.model_name.param_key, *path, innermost_error(error).attribute].join('_')
  end

  def nested_levels(error)
    return [] unless error.is_a?(ActiveModel::NestedError)

    [[error.attribute.to_s.split('.').first, error.inner_error.base], *nested_levels(error.inner_error)]
  end

  def nested_records(error)
    nested_levels(error).map(&:last)
  end

  def nested_record_names(error)
    nested_records(error).to_h { |nested_record| [:"#{nested_record.model_name.element}_name", nested_record.try(:display_name)] }
  end

  def innermost_error(error)
    error.is_a?(ActiveModel::NestedError) ? innermost_error(error.inner_error) : error
  end

  def error_key(error)
    error.options[:message].is_a?(Symbol) ? error.options[:message] : error.type
  end
end
