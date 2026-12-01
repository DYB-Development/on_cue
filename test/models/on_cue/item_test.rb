require "test_helper"

class OnCue::ItemTest < ActiveSupport::TestCase
  setup do
    @widget = Widget.create!(name: "Boiler")
    @account = Account.create!(name: "Acme")
  end

  test "an item links to its record" do
    item = OnCue::Item.create!(record: @widget, account: @account, handler: "reminder", due_at: Time.current)

    assert_equal @widget, item.reload.record
  end

  test "an item belongs to its account" do
    item = OnCue::Item.create!(record: @widget, account: @account, handler: "reminder", due_at: Time.current)

    assert_equal @account, item.reload.account
  end
end
