RSpec.describe 'Unicity indexes of authorization requests' do
  let(:unique_indexes) do
    ActiveRecord::Base.connection.indexes(:authorization_requests).select { |index| index.unique && index.where.present? }
  end

  %w[refused revoked archived].each do |ended_state|
    it "does not let a #{ended_state} request block a new one, as the creation rules allow it" do
      blocking_indexes = unique_indexes.reject { |index| index.where.include?("'#{ended_state}'") }

      expect(blocking_indexes.map(&:name)).to be_empty
    end
  end
end
