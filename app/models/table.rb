class Table < ApplicationRecord
  has_many :table_memberships, dependent: :destroy
  has_many :users, through: :table_memberships
  has_many :seats, dependent: :destroy

  validates :code, presence: true, uniqueness: true
  validates :seat_limit, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 7 }

  enum :status, {
    lobby: "lobby",
    in_progress: "in_progress",
    finished: "finished"
  }, default: "lobby"

  before_validation :ensure_code, on: :create

  private

  def ensure_code
    self.code ||= loop do
      candidate = SecureRandom.alphanumeric(6).upcase
      break candidate unless Table.exists?(code: candidate)
    end
  end
end