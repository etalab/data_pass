RSpec.describe 'API Statut étudiant formation scope on API Particulier forms' do
  let(:forms_offering_formation) do
    %w[
      api-particulier
      api-particulier-gestion-rh-secteur-public
      api-particulier-inscription-administrative-etudiant
      api-particulier-edhec
    ]
  end

  let(:api_particulier_forms) do
    AuthorizationRequestForm.all.select { |form| form.authorization_definition.id.start_with?('api_particulier') }
  end

  def formation_offered_on?(form)
    request = form.authorization_request_class.new(form_uid: form.uid)

    form.authorization_definition.scopes.any? do |scope|
      scope.value == 'mesri_admission_formation' && scope.available?(request)
    end
  end

  it 'is offered only on the generic, public HR, student enrolment and Edhec forms' do
    offering_forms = api_particulier_forms.select { |form| formation_offered_on?(form) }.map(&:uid)

    expect(offering_forms).to match_array(forms_offering_formation)
  end

  it 'is never pre-checked' do
    prechecking_forms = api_particulier_forms.select { |form| Array(form.initialize_with[:scopes]).include?('mesri_admission_formation') }.map(&:uid)

    expect(prechecking_forms).to be_empty
  end
end
