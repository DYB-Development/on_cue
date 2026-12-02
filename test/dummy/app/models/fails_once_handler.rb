class FailsOnceHandler
  cattr_accessor :failed, default: false

  def call(_item)
    return "fired" if failed

    self.class.failed = true
    raise "the first try broke"
  end
end
