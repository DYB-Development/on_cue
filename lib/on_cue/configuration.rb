require "active_support/core_ext/string/inflections"

module OnCue
  class UnknownHandler < ArgumentError; end

  class Configuration
    attr_accessor :time_zone, :current_account_method, :authentication_method, :layout

    def initialize
      @handlers = {}
      @authentication_method = :authenticate_user!
      @layout = "application"
    end

    def register_handler(name, handler)
      @handlers[name.to_s] = handler.to_s
    end

    def registered!(name)
      raise UnknownHandler, "No handler is registered as #{name}" unless @handlers.key?(name.to_s)
    end

    def handler(name)
      @handlers.fetch(name.to_s).constantize
    end
  end

  def self.configuration
    @configuration ||= Configuration.new
  end

  def self.configure
    yield(configuration)
  end

  def self.reset_configuration!
    @configuration = Configuration.new
  end
end
