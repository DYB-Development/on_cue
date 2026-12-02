class FailingHandler
  class Broke < StandardError; end

  def call(_item)
    raise Broke, "the handler broke"
  end
end
