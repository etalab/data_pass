Before do |scenario|
  next unless scenario.source_tag_names.include?('@Pending')

  skip_this_scenario
end
