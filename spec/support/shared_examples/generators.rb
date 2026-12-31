RSpec.shared_context 'with generator', type: :generator do
  destination GeneratorHelpers::ROOT_PATH

  before(:all) do
    prepare_destination
  end
end
