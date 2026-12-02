require "test_helper"

class ScheduleAndFireTest < ActiveSupport::TestCase
  teardown do
    OnCue.reset_configuration!
  end

  test "a record scheduled for a date is handed to its handler once that date starts in the configured zone" do
    OnCue.configure do |config|
      config.time_zone = "America/Chicago"
      config.register_handler(:greeting, "GreetingHandler")
    end
    item = OnCue.schedule(Widget.create!(name: "Boiler"), at: Date.new(2027, 3, 1), handler: :greeting, account: Account.create!(name: "Acme"))

    travel_to Time.find_zone("America/Chicago").local(2027, 3, 1, 0, 1) do
      OnCue::DueJob.perform_now
    end

    assert_equal({ "sent_to" => "Boiler" }, item.reload.result)
  end
end
