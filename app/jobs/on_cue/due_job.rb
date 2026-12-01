module OnCue
  class DueJob < ApplicationJob
    def perform
      Item.where(due_at: ..Time.current).find_each do |item|
        result = OnCue.configuration.handler(item.handler).call(item)
        item.update!(fired_at: Time.current, result: result)
      end
    end
  end
end
