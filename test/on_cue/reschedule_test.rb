require "test_helper"

class OnCue::RescheduleTest < ActiveSupport::TestCase
  setup do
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
end
