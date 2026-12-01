require "on_cue/version"
require "on_cue/configuration"
require "on_cue/engine"

module OnCue
  def self.schedule(record, at:, handler:, account:)
    Item.create!(record: record, account: account, handler: handler.to_s, due_at: at)
  end
end
