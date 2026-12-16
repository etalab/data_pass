class WalletRegistry::ExistingNestedAttributes
  def self.keep(attributes, records)
    new(records).keep(attributes)
  end

  def initialize(records)
    @known_ids = records.map { |record| record.id.to_s }
  end

  def keep(attributes)
    attributes = attributes.to_h if attributes.respond_to?(:permitted?)
    return attributes.select { |_index, nested| existing?(nested) } if attributes.is_a?(Hash)

    Array(attributes).select { |nested| existing?(nested) }
  end

  private

  def existing?(nested)
    id = nested.to_h.with_indifferent_access[:id]
    id.present? && @known_ids.include?(id.to_s)
  end
end
