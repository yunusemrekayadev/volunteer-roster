class Shift < ApplicationRecord
  CATEGORIES = %w[food outdoors community].freeze

  belongs_to :coordinator, class_name: "User", inverse_of: :shifts
  has_many :registrations, dependent: :restrict_with_exception

  validates :title, presence: true, length: { maximum: 100 }
  validates :title_tr, length: { maximum: 100 }
  validates :description, presence: true, length: { maximum: 1800 }
  validates :description_tr, length: { maximum: 1800 }
  validates :location, presence: true, length: { maximum: 120 }
  validates :location_tr, length: { maximum: 120 }
  validates :category, inclusion: { in: CATEGORIES }
  validates :capacity, numericality: { only_integer: true, in: 1..100 }
  validates :starts_at, :ends_at, presence: true
  validate :valid_window

  scope :upcoming, -> { where("starts_at > ?", Time.current).order(:starts_at, :id) }

  def open?
    starts_at > Time.current
  end

  def localized(attribute)
    return public_send(attribute) unless I18n.locale == :tr

    public_send("#{attribute}_tr").presence || public_send(attribute)
  end

  private

  def valid_window
    if new_record? && starts_at && starts_at <= Time.current
      errors.add(:starts_at, :future)
    end
    if starts_at && ends_at && (ends_at <= starts_at || ends_at > starts_at + 24.hours)
      errors.add(:ends_at, :shift_window)
    end
  end
end
