class FiresTheOthersHandler
  def call(item)
    OnCue::Item.where.not(id: item.id).update_all(fired_at: Time.current)
    nil
  end
end
