module OnCue
  class ItemsController < ApplicationController
    def index
      @upcoming = Item.where(account: on_cue_account, fired_at: nil).order(:due_at)
    end
  end
end
