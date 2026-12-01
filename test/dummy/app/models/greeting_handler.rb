class GreetingHandler
  def call(item)
    { "sent_to" => item.record.name }
  end
end
