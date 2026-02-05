class Seat < ApplicationRecord
  belongs_to :table
  belongs_to :user, optional: true # TODO remove this relationship once auth is properly implemented

  validates :position, numericality: { only_integer: true, greater_than: 0 }
  validates :position, uniqueness: { scope: :table_id }
end