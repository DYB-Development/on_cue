module OnCue
  class ApplicationController < ::ApplicationController
    before_action { send(OnCue.configuration.authentication_method) }

    layout -> { OnCue.configuration.layout }

    helper KeystoneUiHelper

    private

    def on_cue_account
      send(OnCue.configuration.current_account_method)
    end
  end
end
