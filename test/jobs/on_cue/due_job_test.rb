require "test_helper"

class OnCue::DueJobTest < ActiveSupport::TestCase
  setup do
    @widget = Widget.create!(name: "Boiler")
    @account = Account.create!(name: "Acme")
    @given = []
    OnCue.configure { |config| config.register_handler(:reminder, ->(item) { @given << item }) }
  end

  teardown do
    OnCue.reset_configuration!
  end

  def schedule(at)
    OnCue.schedule(@widget, at: at, handler: :reminder, account: @account)
  end

  test "gives the named handler each item whose time has passed, with its account" do
    schedule(1.hour.ago)

    OnCue::DueJob.perform_now

    assert_equal [ @account ], @given.map(&:account)
  end

  test "leaves an item whose time has not come" do
    schedule(1.hour.from_now)

    OnCue::DueJob.perform_now

    assert_empty @given
  end

  test "records when a fired item fired" do
    item = schedule(1.hour.ago)

    freeze_time do
      OnCue::DueJob.perform_now

      assert_equal Time.current, item.reload.fired_at
    end
  end
end
