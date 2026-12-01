module OnCue
  class DueJob < ApplicationJob
    def perform
      Item.find_each do |item|
        OnCue.configuration.handler(item.handler).call(item)
      end
    end
  end
end
