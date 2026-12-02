require "test_helper"

class ItemsPageTest < ActionDispatch::IntegrationTest
  setup do
    OnCue.configure { |config| config.current_account_method = :current_account }
    @account = Account.create!(name: "Acme")
    ApplicationController.signed_in_account = @account
  end

  teardown do
    ApplicationController.signed_in_account = nil
    OnCue.reset_configuration!
  end

  def schedule(name, account: @account, at: 1.day.from_now)
    OnCue.schedule(Widget.create!(name: name), at: at, handler: :reminder, account: account)
  end

  test "lists only the items of the account the host app names as current" do
    schedule("Boiler")
    schedule("Furnace", account: Account.create!(name: "Other"))

    get "/on_cue"

    assert_equal [ "Widget #{Widget.find_by!(name: "Boiler").id}" ], css_select("[data-item-record]").map { |cell| cell.text.strip }
  end

  test "lists upcoming items in due order with their time, record and handler" do
    later = schedule("Boiler", at: Time.utc(2027, 3, 2, 14, 0))
    sooner = schedule("Furnace", at: Time.utc(2027, 3, 1, 9, 30))

    get "/on_cue"

    assert_equal [ "Mar 1, 2027 9:30 AM Widget #{sooner.record_id} reminder", "Mar 2, 2027 2:00 PM Widget #{later.record_id} reminder" ],
      css_select("[data-upcoming] [data-item-row]").map { |row| row.text.squish }
  end
end
