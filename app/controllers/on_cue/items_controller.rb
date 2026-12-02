module OnCue
  class ItemsController < ApplicationController
    def index
      items = Item.where(account: on_cue_account)
      @upcoming = items.where(fired_at: nil).order(:due_at)
      @fired = items.where.not(fired_at: nil).order(fired_at: :desc)
    end
  end
end
