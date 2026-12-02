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
end
