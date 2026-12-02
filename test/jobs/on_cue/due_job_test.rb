require "test_helper"

class OnCue::DueJobTest < ActiveSupport::TestCase
  setup do
    @widget = Widget.create!(name: "Boiler")
    @account = Account.create!(name: "Acme")
    ReminderHandler.given.clear
    OnCue.configure { |config| config.register_handler(:reminder, "ReminderHandler") }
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

    assert_equal [ @account ], ReminderHandler.given
  end

  test "leaves an item whose time has not come" do
    schedule(1.hour.from_now)

    OnCue::DueJob.perform_now

    assert_empty ReminderHandler.given
  end

  test "records when a fired item fired" do
    item = schedule(1.hour.ago)

    freeze_time do
      OnCue::DueJob.perform_now

      assert_equal Time.current, item.reload.fired_at
    end
  end

  test "records what the handler returned" do
    OnCue.configure { |config| config.register_handler(:greeting, "GreetingHandler") }
    item = OnCue.schedule(@widget, at: 1.hour.ago, handler: :greeting, account: @account)

    OnCue::DueJob.perform_now

    assert_equal({ "sent_to" => "Boiler" }, item.reload.result)
  end

  test "does not fire an item that has already fired" do
    schedule(1.hour.ago)
    OnCue::DueJob.perform_now

    OnCue::DueJob.perform_now

    assert_equal [ @account ], ReminderHandler.given
  end

  test "reports an item whose handler raises an error to the app's error reporter" do
    OnCue.configure { |config| config.register_handler(:failing, "FailingHandler") }
    OnCue.schedule(@widget, at: 1.hour.ago, handler: :failing, account: @account)

    assert_error_reported(FailingHandler::Broke) { OnCue::DueJob.perform_now }
  end

  test "leaves an item unfired by an error to be fired on the next run" do
    FailsOnceHandler.failed = false
    OnCue.configure { |config| config.register_handler(:fails_once, "FailsOnceHandler") }
    item = OnCue.schedule(@widget, at: 1.hour.ago, handler: :fails_once, account: @account)
    OnCue::DueJob.perform_now

    OnCue::DueJob.perform_now

    assert_equal "fired", item.reload.result
  end

  test "fires the other due items when one item's handler raises an error" do
    OnCue.configure { |config| config.register_handler(:failing, "FailingHandler") }
    OnCue.schedule(@widget, at: 2.hours.ago, handler: :failing, account: @account)
    schedule(1.hour.ago)

    OnCue::DueJob.perform_now

    assert_equal [ @account ], ReminderHandler.given
  end

  test "does not fire an item another run fired after this run found it" do
    OnCue.configure { |config| config.register_handler(:fires_the_others, "FiresTheOthersHandler") }
    OnCue.schedule(@widget, at: 2.hours.ago, handler: :fires_the_others, account: @account)
    schedule(1.hour.ago)

    OnCue::DueJob.perform_now

    assert_empty ReminderHandler.given
  end
end
