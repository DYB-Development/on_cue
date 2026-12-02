module OnCue
  class DueJob < ApplicationJob
    def perform
      Item.where(fired_at: nil, due_at: ..Time.current).find_each do |item|
        fire(item)
      rescue => error
        Rails.error.report(error, context: { on_cue_item_id: item.id })
      end
    end

    private

    def fire(item)
      item.with_lock do
        next if item.fired_at

        result = OnCue.configuration.handler(item.handler).new.call(item)
        item.update!(fired_at: Time.current, result: result)
      end
    end
  end
end
