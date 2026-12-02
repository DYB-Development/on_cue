module OnCue
  module ApplicationHelper
    def on_cue_time(time)
      time.in_time_zone(OnCue.configuration.time_zone || Time.zone).strftime("%b %-d, %Y %-l:%M %p")
    end
  end
end
