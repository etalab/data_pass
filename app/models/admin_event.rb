class AdminEvent < ApplicationRecord
  REASON_REQUIRED = %w[setting_updated setting_reset].freeze

  validates :name, presence: true
  validates :reason, presence: true, if: :reason_required?

  belongs_to :admin,
    class_name: 'User',
    inverse_of: :admin_events

  belongs_to :entity,
    polymorphic: true

  def reason_required?
    REASON_REQUIRED.include?(name)
  end
end
