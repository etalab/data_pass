class Setting::Journal
  SHOWN_CHANGES = 10

  def self.last_change_by_key
    changes
      .select('DISTINCT ON (admin_events.entity_id) admin_events.*')
      .reorder(:entity_id, created_at: :desc)
      .select(&:entity)
      .index_by { |change| change.entity.key.to_sym }
  end

  def self.of(key)
    changes.where(entity_id: Setting.where(key: key.to_s).select(:id)).limit(SHOWN_CHANGES)
  end

  def self.changes
    AdminEvent
      .where(entity_type: 'Setting', name: AdminEvent::REASON_REQUIRED)
      .includes(:admin, :entity)
      .order(created_at: :desc)
  end
  private_class_method :changes
end
