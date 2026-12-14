InstallPlugin do |config|
  config.on_event :test_step_finished do |event|
    next unless event.test_step.hook? && event.result.failed?

    exception = event.result.exception
    warn "\n#{event.test_step.location} : #{exception.class} : #{exception.message}"
    warn exception.backtrace.first(10).join("\n") if exception.backtrace
  end
end
