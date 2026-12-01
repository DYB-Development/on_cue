require "test_helper"

class OnCue::ConfigurationTest < ActiveSupport::TestCase
  teardown do
    OnCue.reset_configuration!
  end

  test "finds a handler registered by name in the setup block" do
    handler = ->(item) { item }

    OnCue.configure { |config| config.register_handler(:reminder, handler) }

    assert_equal handler, OnCue.configuration.handler("reminder")
  end
end
