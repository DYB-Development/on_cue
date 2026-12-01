module OnCue
  class DueJob < ApplicationJob
    def perform
      Item.where(due_at: ..Time.current).find_each do |item|
        OnCue.configuration.handler(item.handler).call(item)
        item.update!(fired_at: Time.current)
      end
    end
  end
end
