class ReminderHandler
  def self.given
    @given ||= []
  end

  def call(item)
    self.class.given << item.account
  end
end
