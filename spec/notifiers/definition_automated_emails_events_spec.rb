RSpec.describe 'Automated emails wiring events' do
  let(:events) { YAML.load_file(Rails.root.join('spec/notifiers/definition_automated_emails.yaml'), aliases: true)['authorization_request_events'] }
  let(:events_with_a_spec) { Rails.root.glob('spec/notifiers/definition_automated_emails/*_spec.rb').map { |path| path.basename('_spec.rb').to_s } }

  it 'has one spec file per event' do
    expect(events_with_a_spec).to match_array(events)
  end
end
