class TableMembership < ApplicationRecord
  belongs_to :table
  belongs_to :user

  validates :user_id, uniqueness: { scope: :table_id }
end