module OnCue
  class DueJob < ApplicationJob
    def perform
      Item.where(fired_at: nil, due_at: ..Time.current).find_each do |item|
        result = OnCue.configuration.handler(item.handler).new.call(item)
        item.update!(fired_at: Time.current, result: result)
      end
    end
  end
end
