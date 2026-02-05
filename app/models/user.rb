class User < ApplicationRecord
  has_secure_password

  has_many :table_memberships, dependent: :destroy
  has_many :tables, through: :table_memberships
  has_many :seats, dependent: :nullify # I don't like this relationship, should be realistically handled through the TableMembership

  validates :name, presence: true, uniqueness: true
end
