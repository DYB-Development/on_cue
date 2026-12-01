require "test_helper"

class OnCue::ScheduleTest < ActiveSupport::TestCase
  setup do
    @widget = Widget.create!(name: "Boiler")
    @account = Account.create!(name: "Acme")
  end

  test "schedules an item for a record and an account at a time" do
    at = Time.utc(2027, 3, 1, 14, 30)

    item = OnCue.schedule(@widget, at: at, handler: :reminder, account: @account)

    assert_equal [ @widget, @account, "reminder", at ], item.reload.values_at(:record, :account, :handler, :due_at)
  end
end
