# on_cue

A Rails engine that stores an item for a record at a time, and calls the handler the host app registered for it once that time has passed.

## Installation

```ruby
gem "on_cue"
```

Create the items table:

```sh
bin/rails generate on_cue:install
bin/rails db:migrate
```

Set up on_cue in an initializer:

```ruby
OnCue.configure do |config|
  config.register_handler(:renewal_reminder, "RenewalReminder")
  config.time_zone = "America/Chicago"
  config.current_account_method = :current_account
end
```

A handler is a class named by a string. Each due item gets a new instance of it, and its `call` method is given the item. What it returns is stored on the item as its result.

Scheduling an item for a handler that is not registered raises `OnCue::UnknownHandler`, naming the handler. When a handler raises an error, the error is reported through `Rails.error`, the item stays unfired and is tried again on the next run, and the other due items still fire. Each item is locked while it fires, so two runs of the job at once fire it only once.

Run `OnCue::DueJob` on a recurring schedule in the host app, such as every minute in `config/recurring.yml` with Solid Queue:

```yaml
on_cue_due:
  class: OnCue::DueJob
  schedule: every minute
```

## The items page

Mount the engine to give each account a page listing its upcoming items in due order and its fired items, most recent first:

```ruby
mount OnCue::Engine => "/scheduled"
```

The page's controller inherits from the host's `ApplicationController` and is drawn with Keystone UI. It lists the items of the account `current_account_method` returns, and runs the host's sign-in check first:

```ruby
OnCue.configure do |config|
  config.current_account_method = :current_account
  config.authentication_method = :authenticate_user!
  config.layout = "application"
end
```

`authentication_method` defaults to `:authenticate_user!` and `layout` to `"application"`.

## Usage

```ruby
OnCue.schedule(contract, at: contract.ends_on, handler: :renewal_reminder, account: contract.account)
```

`at:` takes a time, or a date meaning the start of that day in the business time zone. Each run of `OnCue::DueJob` calls the named handler once for every item whose time has passed and that has not fired, then records when it fired.

When the date moves, reschedule the record and handler:

```ruby
OnCue.reschedule(contract, at: contract.ends_on, handler: :renewal_reminder, account: contract.account)
```

It moves the record's unfired item for that handler to the new time, or schedules one when there is none. Fired items are left as they are.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
