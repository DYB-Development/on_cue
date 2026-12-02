module OnCue
  class ItemsController < ApplicationController
    def index
      @items = Item.where(account: on_cue_account)
    end
  end
end
