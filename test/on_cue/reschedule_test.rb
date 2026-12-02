require "test_helper"

class OnCue::RescheduleTest < ActiveSupport::TestCase
  teardown do
    OnCue.reset_configuration!
  end

  setup do
    OnCue.configure { |config| config.register_handler(:reminder, "ReminderHandler") }
    @widget = Widget.create!(name: "Boiler")
    @account = Account.create!(name: "Acme")
  end

  def reschedule(at)
    OnCue.reschedule(@widget, at: at, handler: :reminder, account: @account)
  end

  test "moves the record's unfired item for the handler to the new time" do
    item = OnCue.schedule(@widget, at: Time.utc(2027, 3, 1), handler: :reminder, account: @account)

    reschedule(Time.utc(2027, 4, 1))

    assert_equal Time.utc(2027, 4, 1), item.reload.due_at
  end

  test "leaves an item unchanged when rescheduled to the time it already has" do
    item = OnCue.schedule(@widget, at: Time.utc(2027, 3, 1), handler: :reminder, account: @account)

    travel 1.day do
      reschedule(Time.utc(2027, 3, 1))
    end

    assert_equal item.updated_at, item.reload.updated_at
  end

  test "leaves a fired item as it is" do
    fired = OnCue.schedule(@widget, at: Time.utc(2027, 3, 1), handler: :reminder, account: @account)
    fired.update!(fired_at: Time.utc(2027, 3, 1))

    reschedule(Time.utc(2028, 3, 1))

    assert_equal Time.utc(2027, 3, 1), fired.reload.due_at
  end

  test "schedules a new item when the record has no unfired item for the handler" do
    reschedule(Time.utc(2027, 4, 1))

    assert_equal [ @widget, @account, "reminder", Time.utc(2027, 4, 1) ], OnCue::Item.sole.values_at(:record, :account, :handler, :due_at)
  end
end
