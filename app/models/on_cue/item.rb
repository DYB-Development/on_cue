module OnCue
  class Item < ApplicationRecord
    belongs_to :account, polymorphic: true
    belongs_to :record, polymorphic: true
  end
end
