require "test_helper"

class OnCue::ItemTest < ActiveSupport::TestCase
  test "an item links to its record" do
    widget = Widget.create!(name: "Boiler")

    item = OnCue::Item.create!(record: widget)

    assert_equal widget, item.reload.record
  end
end
