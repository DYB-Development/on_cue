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

  test "keeps the business time zone set in the setup block" do
    OnCue.configure { |config| config.time_zone = "America/Chicago" }

    assert_equal "America/Chicago", OnCue.configuration.time_zone
  end

  test "keeps the name of the method that gives the current account" do
    OnCue.configure { |config| config.current_account_method = :current_account }

    assert_equal :current_account, OnCue.configuration.current_account_method
  end
end
