require "test_helper"

class OnCue::ScheduleTest < ActiveSupport::TestCase
  teardown do
    OnCue.reset_configuration!
  end

  setup do
    OnCue.configure { |config| config.register_handler(:reminder, "ReminderHandler") }
    @widget = Widget.create!(name: "Boiler")
    @account = Account.create!(name: "Acme")
  end

  test "schedules an item for a record and an account at a time" do
    at = Time.utc(2027, 3, 1, 14, 30)

    item = OnCue.schedule(@widget, at: at, handler: :reminder, account: @account)

    assert_equal [ @widget, @account, "reminder", at ], item.reload.values_at(:record, :account, :handler, :due_at)
  end

  test "schedules an item at a date for the start of that day in the business time zone" do
    OnCue.configure { |config| config.time_zone = "America/Chicago" }

    item = OnCue.schedule(@widget, at: Date.new(2027, 3, 1), handler: :reminder, account: @account)

    assert_equal Time.utc(2027, 3, 1, 6), item.reload.due_at
  end

  test "refuses to schedule an item for a handler that is not registered, naming the handler" do
    error = assert_raises(OnCue::UnknownHandler) { OnCue.schedule(@widget, at: 1.day.from_now, handler: :nobody_registered, account: @account) }

    assert_equal "No handler is registered as nobody_registered", error.message
  end
end
