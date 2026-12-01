module OnCue
  class Item < ApplicationRecord
    belongs_to :record, polymorphic: true
  end
end
