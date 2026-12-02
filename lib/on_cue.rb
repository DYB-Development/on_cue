require "on_cue/version"
require "on_cue/configuration"
require "keystone_ui"
require "on_cue/engine"

module OnCue
  def self.schedule(record, at:, handler:, account:)
    configuration.registered!(handler)
    Item.create!(record: record, account: account, handler: handler.to_s, due_at: due_at(at))
  end

  def self.reschedule(record, at:, handler:, account:)
    item = Item.find_by(record: record, handler: handler.to_s, fired_at: nil)
    item ? item.update!(due_at: due_at(at)) : schedule(record, at: at, handler: handler, account: account)
  end

  def self.due_at(at)
    at.is_a?(Date) ? at.in_time_zone(configuration.time_zone) : at
  end
  private_class_method :due_at
end
