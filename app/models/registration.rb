class Registration < ApplicationRecord
  belongs_to :shift
  belongs_to :user

  enum :status, { confirmed: "confirmed", waitlisted: "waitlisted" }, validate: true

  scope :in_queue_order, -> { order(:created_at, :id) }
end
