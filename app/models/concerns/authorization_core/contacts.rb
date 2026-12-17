module AuthorizationCore::Contacts
  extend ActiveSupport::Concern

  include AuthorizationCore::Attributes

  COMMON_CONTACT_ATTRIBUTES = %w[email phone_number].freeze

  included do
    unless respond_to?(:contacts)
      def self.contacts
        @contacts ||= []
      end

      def self.contact_types
        contacts.map(&:type)
      end

      def self.contact_attributes
        %w[
          family_name
          given_name
          email
          phone_number
          job_title
        ]
      end

      def self.contact(kind, validation_condition:, options: {})
        definition = ContactDefinition.new(kind, options)

        class_eval do
          define_contact_type_methods(kind)
          define_contact_attributes(definition, validation_condition:)

          contacts << definition
        end
      end

      private

      def self.define_contact_type_methods(kind)
        validates "#{kind}_type", inclusion: { in: %w[person organization] }

        store_accessor :data, "#{kind}_type"

        define_method(:"#{kind}_type") do
          data["#{kind}_type"] || 'person'
        end
      end

      def self.define_contact_attributes(definition, validation_condition:)
        kind = definition.type

        contact_attributes.each do |attr|
          store_contact_attribute(kind, attr)
          validate_contact_attribute_presence(kind, attr, validation_condition) if definition.required_attribute?(attr)
          validate_contact_email_format(definition, validation_condition) if attr == 'email'
        end
      end

      def self.validate_contact_email_format(definition, validation_condition)
        validates "#{definition.type}_email", format: definition.email_format, if: validation_condition
      end

      def self.validate_contact_attribute_presence(kind, attr, validation_condition)
        validates "#{kind}_#{attr}", presence: true, if: contact_attribute_validation_condition(kind, attr, validation_condition)
      end

      def self.store_contact_attribute(kind, attr)
        store_accessor :data, "#{kind}_#{attr}"

        if attr.in?(COMMON_CONTACT_ATTRIBUTES)
          override_primitive_write("#{kind}_#{attr}", sanitize_options: { downcase: true, strip: true })
        else
          override_primitive_write("#{kind}_#{attr}")
        end
      end

      def self.contact_attribute_validation_condition(kind, attr, validation_condition)
        return validation_condition if attr.in?(COMMON_CONTACT_ATTRIBUTES)

        -> { send(:"#{kind}_type") == 'person' && validation_condition.call(self) }
      end
    end
  end

  def contacts
    @contacts ||= contact_types.map { |type| Contact.new(type, self) }
  end

  def contact_definitions
    self.class.contacts
  end

  delegate :contact_types, to: :class
end
