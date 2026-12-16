RSpec.describe SaveAuthorizationRequest, type: :interactor do
  subject(:result) do
    described_class.call(authorization_request:, save_context: :create)
  end

  let(:organization) { create(:organization) }
  let(:authorization_request) { build(:authorization_request, :portail_hubee_demarche_certdc, organization:) }

  context 'when a concurrent request took the unicity slot after the validation' do
    before do
      create(:authorization_request, :portail_hubee_demarche_certdc, organization:)
      allow_any_instance_of(AuthorizationRequestCreationRules).to receive(:unicity_violated?).and_return(false) # rubocop:disable RSpec/AnyInstance
    end

    it 'fails with the unicity error instead of raising the database error' do
      expect(result).to be_a_failure
      expect(authorization_request.errors.added?(:base, :already_exists)).to be true
    end
  end
end
