class User < ApplicationRecord
  has_secure_password

  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, uniqueness: true, length: { maximum: 254 }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, inclusion: { in: %w[coordinator volunteer] }
  validates :password, length: { minimum: 12 }, if: -> { password.present? }

  has_many :registrations, dependent: :restrict_with_exception
  has_many :shifts, foreign_key: :coordinator_id, inverse_of: :coordinator, dependent: :restrict_with_exception

  def coordinator?
    role == "coordinator"
  end

  def volunteer?
    role == "volunteer"
  end
end
