RSpec.describe AuthorizationCore::Contacts do
  def request_class_with_contact(options = {})
    Class.new(AuthorizationRequest) do
      def self.name
        'AuthorizationRequest::ContactsSpecDummy'
      end

      contact :contact_spec, validation_condition: ->(_record) { true }, options:
    end
  end

  def email_errors_for(request_class, email)
    request = request_class.new(contact_spec_email: email)
    request.validate

    request.errors.where(:contact_spec_email).map(&:type)
  end

  it 'checks the email format by default' do
    expect(email_errors_for(request_class_with_contact, 'camille.martin@')).to include(:invalid)
  end

  it 'checks the email against the format given by the form' do
    request_class = request_class_with_contact(email_format: { with: /\A[^@\s]+@[^@\s]+\.[a-z]+\z/, message: :spec_format })

    expect([email_errors_for(request_class, 'camille.martin@clamart'), email_errors_for(request_class, 'camille.martin@clamart.fr')]).to eq([[:invalid], []])
  end

  it 'checks the format of an optional email' do
    expect(email_errors_for(request_class_with_contact(optional: %w[email]), 'camille.martin@')).to eq([:invalid])
  end

  it 'lists the errors of a contact in the order of the form fields' do
    request = request_class_with_contact.new
    request.validate

    contact_errors = request.errors.attribute_names.grep(/\Acontact_spec_/).map { |attribute| attribute.to_s.delete_prefix('contact_spec_') }

    expect(contact_errors).to eq(%w[family_name given_name email phone_number job_title])
  end
end
